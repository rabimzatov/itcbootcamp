#!/usr/bin/env bash
# Откат лаборатории повторения 2. Запуск: sudo bash reset.sh
# Пакеты (nginx, ufw) не удаляет, настройки ufw возвращает к состоянию до break.sh.
export LC_ALL=C
[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
STATE=/var/lib/lab2
[[ -f /root/.lab2_broken ]] || { echo "Лаборатория не развёрнута, откатывать нечего."; exit 0; }

echo "Firewall"
if [[ -d $STATE/ufw && -f $STATE/ufw.default ]]; then
  ufw --force disable >/dev/null
  rm -rf /etc/ufw
  cp -a "$STATE/ufw" /etc/ufw
  cp -a "$STATE/ufw.default" /etc/default/ufw
  if [[ -f $STATE/ufw.was_active ]]; then ufw --force enable >/dev/null; fi
fi

echo "Nginx"
rm -f /etc/nginx/sites-enabled/shop /etc/nginx/sites-available/shop
rm -f /var/log/nginx/shop.access.log /var/log/nginx/shop.error.log
if nginx -t -q; then systemctl restart nginx; else echo "  Внимание: nginx -t находит ошибки в других конфигах"; fi

echo "Приложения"
systemctl disable --now shop.service shop-admin.service >/dev/null 2>&1
rm -rf /etc/systemd/system/shop.service /etc/systemd/system/shop-admin.service \
       /etc/systemd/system/shop.service.d /etc/systemd/system/shop-admin.service.d
systemctl daemon-reload
systemctl reset-failed shop.service shop-admin.service >/dev/null 2>&1
rm -rf /srv/shop

echo "Сеть"
for ns in client appsrv; do
  ip link del "v-$ns" 2>/dev/null
  ip netns del "$ns" 2>/dev/null
  rm -f "/usr/local/bin/$ns"
done
rm -rf /etc/netns/client
rmdir /etc/netns 2>/dev/null

rm -f /usr/local/bin/netcheck.sh
rm -rf "$STATE"
rm -f /root/.lab2_broken
echo "Готово: ВМ возвращена в исходное состояние."
