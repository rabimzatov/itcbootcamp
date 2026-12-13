#!/usr/bin/env bash
# Откат лаборатории повторения 1. Запуск: sudo bash reset.sh
# Удаляет всё, что создал break.sh, а также пользователя intern и /srv/project.
[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }

echo "Тикет 4: report-gen"
rm -f /etc/cron.d/reports
pkill -x report-gen 2>/dev/null
rm -f /usr/local/bin/report-gen

echo "Тикет 3: бэкап"
rm -f /etc/cron.d/backup /usr/local/bin/backup.sh /etc/profile.d/tools.sh /var/log/backup.log
rm -rf /opt/tools /var/backups/etc

echo "Тикет 2: webapp"
systemctl disable --now webapp.service >/dev/null 2>&1
rm -f /etc/systemd/system/webapp.service
rm -rf /etc/systemd/system/webapp.service.d
systemctl daemon-reload
systemctl reset-failed webapp.service >/dev/null 2>&1
rm -rf /opt/webapp
id webapp >/dev/null 2>&1 && userdel webapp

echo "Тикет 1: диски"
umount /srv/data 2>/dev/null
umount /srv/cache 2>/dev/null
sed -i '\#^/srv/images/#d' /etc/fstab
rm -rf /srv/images /srv/data /srv/cache

echo "Тикет 5: стажёр"
id intern >/dev/null 2>&1 && userdel -r intern 2>/dev/null
getent group developers >/dev/null && groupdel developers
rm -rf /srv/project

echo "Бонус: healthcheck"
rm -f /usr/local/bin/healthcheck.sh /var/log/healthcheck.log
sed -i '/healthcheck\.sh/d' /etc/crontab 2>/dev/null
rm -f /etc/cron.d/healthcheck

systemctl reload cron 2>/dev/null || systemctl restart cron
rm -f /root/.lab1_broken
echo "Готово: ВМ возвращена в исходное состояние."
