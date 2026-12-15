#!/usr/bin/env bash
# Лаборатория повторения 2: «Сайт не открывается».
# Ломает УЧЕБНУЮ ВМ (Ubuntu/Debian). Запуск: sudo bash break.sh
# Откат: sudo bash reset.sh
# Маршруты и адреса самой ВМ не меняются: «клиент» и «сервер приложений» —
# это отдельные сетевые пространства имён (network namespaces).
set -euo pipefail
export LC_ALL=C

STATE=/var/lib/lab2
MARK=/root/.lab2_broken

[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
if [[ -f $MARK ]]; then
  echo "Лаборатория уже развёрнута. Сначала: sudo bash reset.sh"; exit 1
fi
if systemctl is-active --quiet k3s 2>/dev/null; then
  echo "На ВМ работает k3s: Traefik занимает порт 80. Нужна другая ВМ."; exit 1
fi
for port in 80 3000 9000; do
  busy=$(ss -Hltnp "sport = :$port")
  if [[ -n $busy ]] && ! { [[ $port == 80 ]] && grep -q nginx <<<"$busy"; }; then
    echo "Порт $port уже занят:"; echo "$busy"; exit 1
  fi
done
if ip -4 addr | grep -qE 'inet 10\.(50|60)\.0\.'; then
  echo "Сеть 10.50.0.0/24 или 10.60.0.0/24 уже используется на этой ВМ."; exit 1
fi

echo "[0/5] Пакеты"
pkgs=()
command -v nginx   >/dev/null || pkgs+=(nginx)
command -v ufw     >/dev/null || pkgs+=(ufw)
command -v python3 >/dev/null || pkgs+=(python3)
command -v curl    >/dev/null || pkgs+=(curl)
command -v ping    >/dev/null || pkgs+=(iputils-ping)
if (( ${#pkgs[@]} )); then
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${pkgs[@]}" >/dev/null
fi

# С этого места есть что откатывать
date > "$MARK"
mkdir -p "$STATE"
cp -a /etc/ufw "$STATE/ufw"
cp -a /etc/default/ufw "$STATE/ufw.default"
if ufw status | grep -q '^Status: active'; then touch "$STATE/ufw.was_active"; fi

echo "[1/5] Сеть: client и appsrv"
ip netns add client
ip link add v-client type veth peer name eth0 netns client
ip addr add 10.50.0.1/24 dev v-client
ip link set v-client up
ip -n client addr add 10.50.0.2/24 dev eth0
ip -n client link set lo up
ip -n client link set eth0 up
ip -n client route add default via 10.50.0.1

ip netns add appsrv
ip link add v-appsrv type veth peer name eth0 netns appsrv
ip addr add 10.60.0.1/24 dev v-appsrv
ip link set v-appsrv up
ip -n appsrv addr add 10.60.0.10/24 dev eth0
ip -n appsrv link set lo up
ip -n appsrv link set eth0 up
# у appsrv нет маршрута по умолчанию

for ns in client appsrv; do
  cat > "/usr/local/bin/$ns" <<EOF
#!/bin/bash
# Выполнить команду на машине $ns. Без аргументов — открыть на ней оболочку.
[[ \$EUID -eq 0 ]] || exec sudo "\$0" "\$@"
if [[ \$# -eq 0 ]]; then
  exec ip netns exec $ns bash --rcfile <(echo "PS1='[$ns] # '")
fi
exec ip netns exec $ns "\$@"
EOF
  chmod 755 "/usr/local/bin/$ns"
done

mkdir -p /etc/netns/client
cat > /etc/netns/client/hosts <<'EOF'
127.0.0.1   localhost client
10.50.0.99  shop.lab
EOF

echo "[2/5] Приложения shop и shop-admin"
mkdir -p /srv/shop/app /srv/shop/admin /srv/shop/static
echo '<h1>shop OK</h1>'  > /srv/shop/app/index.html
echo '<h1>admin OK</h1>' > /srv/shop/admin/index.html
echo 'logo OK'           > /srv/shop/static/logo.txt
chmod -R u=rwX,go=rX /srv/shop
chmod 700 /srv/shop/static
cat > /etc/systemd/system/shop.service <<'EOF'
[Unit]
Description=Shop application
After=network.target

[Service]
User=nobody
Environment=PYTHONUNBUFFERED=1
ExecStart=/usr/bin/python3 -m http.server 3000 --bind 127.0.0.1 --directory /srv/shop/app
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
sed -e 's/Shop application/Shop admin panel/' -e 's/3000/9000/' -e 's#/srv/shop/app#/srv/shop/admin#' \
  /etc/systemd/system/shop.service > /etc/systemd/system/shop-admin.service
systemctl daemon-reload
systemctl enable --now shop.service shop-admin.service >/dev/null 2>&1

echo "[3/5] Nginx"
cat > /etc/nginx/sites-available/shop <<'EOF'
server {
    listen 80;
    server_name shop.lab;

    access_log /var/log/nginx/shop.access.log;
    error_log  /var/log/nginx/shop.error.log;

    location / {
        proxy_pass http://127.0.0.1:3001;
    }

    location /static/ {
        alias /srv/shop/static/;
    }
}
EOF
ln -sf /etc/nginx/sites-available/shop /etc/nginx/sites-enabled/shop
nginx -t -q
systemctl enable nginx >/dev/null 2>&1
systemctl restart nginx

echo "[4/5] Firewall"
# Сначала разрешаем SSH (все порты, где его видно), и только потом включаем ufw
ssh_ports=$( { echo 22
  sshd -T 2>/dev/null | awk '$1 == "port" {print $2}' || true
  ss -Htnp state established 2>/dev/null | awk '/"sshd/ {n = split($3, a, ":"); print a[n]}' || true
} | sort -un)
ufw --force reset >/dev/null
ufw default deny incoming >/dev/null
ufw default allow outgoing >/dev/null
for p in $ssh_ports; do ufw allow "$p/tcp" >/dev/null; done
ufw allow from 10.50.0.0/24 to any port 9000 proto tcp >/dev/null
ufw --force enable >/dev/null

echo "[5/5] Готово"
echo
echo "SSH разрешён на портах:" $ssh_ports
echo "Команда на машине клиента:     client curl -m 5 http://shop.lab"
echo "Команда на сервере приложений: appsrv ip route"
echo "Проверка прогресса:            sudo bash check.sh"
echo "ВМ не перезагружать: client и appsrv пропадут (тогда reset.sh и снова break.sh)."
