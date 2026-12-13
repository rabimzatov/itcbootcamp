#!/usr/bin/env bash
# Лаборатория повторения 1: «Принять чужой сервер».
# Ломает УЧЕБНУЮ ВМ (Ubuntu/Debian). Запуск: sudo bash break.sh
# Откат: sudo bash reset.sh
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
for cmd in python3 mkfs.ext4 fallocate cron; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Не найдено: $cmd"; exit 1; }
done
if [[ -f /root/.lab1_broken ]]; then
  echo "Лаборатория уже развёрнута. Сначала: sudo bash reset.sh"; exit 1
fi

echo "[1/5] Тикет 1: диски"
mkdir -p /srv/images /srv/data /srv/cache
fallocate -l 300M /srv/images/data.img
fallocate -l 64M  /srv/images/cache.img
mkfs.ext4 -q -F /srv/images/data.img
mkfs.ext4 -q -F -N 1024 /srv/images/cache.img   # мало inode специально
echo '/srv/images/data.img   /srv/data   ext4  loop,nofail  0  2' >> /etc/fstab
echo '/srv/images/cache.img  /srv/cache  ext4  loop,nofail  0  2' >> /etc/fstab
mount /srv/data
mount /srv/cache

# /srv/data: место забито старым «архивным» логом в скрытом каталоге
mkdir -p /srv/data/app/logs/.archive
for i in 1 2 3; do echo "$(date '+%F %T') INFO request handled" >> /srv/data/app/logs/app.log; done
avail_kb=$(df --output=avail -k /srv/data | tail -1 | tr -d ' ')
fallocate -l "$(( avail_kb - 256 ))K" /srv/data/app/logs/.archive/app-2024-12.log
dd if=/dev/zero of=/srv/data/app/logs/.archive/app-2025-01.log bs=4k 2>/dev/null || true

# /srv/cache: место есть, но кончились inode (тысячи мелких файлов сессий)
mkdir -p /srv/cache/sessions
i=0
while touch "/srv/cache/sessions/sess_$i" 2>/dev/null; do i=$((i + 1)); done

echo "[2/5] Тикет 2: сервис webapp"
id webapp >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin webapp
mkdir -p /opt/webapp/www /opt/webapp/bin
echo '<h1>webapp OK</h1>' > /opt/webapp/www/index.html
cat > /opt/webapp/bin/start.sh <<'EOF'
#!/bin/bash
exec python3 -m http.server 8080 --directory /opt/webapp/www
EOF
chown -R root:root /opt/webapp
chmod 700 /opt/webapp               # поломка 1: webapp не может войти в каталог
chmod 644 /opt/webapp/bin/start.sh  # поломка 2: скрипт не исполняемый
cat > /etc/systemd/system/webapp.service <<'EOF'
[Unit]
Description=Demo web application
After=network.target

[Service]
User=webapp
WorkingDirectory=/opt/webapp
ExecStart=/opt/webapp/bin/start.sh
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable webapp.service >/dev/null 2>&1
systemctl start webapp.service >/dev/null 2>&1 || true

echo "[3/5] Тикет 3: бэкап по cron"
mkdir -p /opt/tools/bin /var/backups/etc
cat > /opt/tools/bin/rotate-backups <<'EOF'
#!/bin/bash
# Оставляет 5 последних архивов
ls -1t /var/backups/etc/etc-*.tar.gz 2>/dev/null | tail -n +6 | xargs -r rm -f
EOF
chmod 755 /opt/tools/bin/rotate-backups
# В интерактивной оболочке /opt/tools/bin есть в PATH, а у cron — нет
echo 'export PATH="$PATH:/opt/tools/bin"' > /etc/profile.d/tools.sh
cat > /usr/local/bin/backup.sh <<'EOF'
#!/bin/bash
set -e
tar -czf "/var/backups/etc/etc-$(date +%F_%H%M).tar.gz" -C / etc/ssh etc/cron.d etc/systemd/system
rotate-backups
echo "$(date '+%F %T') backup OK" >> /var/log/backup.log
EOF
chmod 644 /usr/local/bin/backup.sh   # поломка 1: не исполняемый
cat > /etc/cron.d/backup <<'EOF'
# Бэкап ключевых конфигов каждые 2 минуты
*/2 * * * * root /usr/local/bin/backup.sh
EOF
chmod 644 /etc/cron.d/backup

echo "[4/5] Тикет 4: процесс-пожиратель CPU"
cp /usr/bin/yes /usr/local/bin/report-gen
cat > /etc/cron.d/reports <<'EOF'
# Генерация отчётов
* * * * * root pgrep -x report-gen >/dev/null || /usr/local/bin/report-gen >/dev/null 2>&1 &
EOF
chmod 644 /etc/cron.d/reports
setsid nohup /usr/local/bin/report-gen >/dev/null 2>&1 < /dev/null &

echo "[5/5] Тикет 5: подготовка для стажёра"
getent group developers >/dev/null || groupadd developers
mkdir -p /srv/project
chown root:root /srv/project
chmod 755 /srv/project

systemctl reload cron 2>/dev/null || systemctl restart cron
date > /root/.lab1_broken
echo
echo "Готово. Сервер «сломан». Проверка прогресса: sudo bash check.sh"
