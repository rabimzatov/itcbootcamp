#!/usr/bin/env bash
# Проверка лаборатории повторения 1. Запуск: sudo bash check.sh
[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }

pass=0; total=0
ok()   { echo "  ✅ $1"; pass=$((pass + 1)); total=$((total + 1)); }
fail() { echo "  ❌ $1"; total=$((total + 1)); }
pct()  { df --output="$1" "$2" 2>/dev/null | tail -1 | tr -dc '0-9'; }

echo "Тикет 1. Диски"
if mountpoint -q /srv/data && [[ $(pct pcent /srv/data) -lt 90 ]]; then ok "/srv/data: место освобождено ($(pct pcent /srv/data)%)"
else fail "/srv/data: занято $(pct pcent /srv/data)% (нужно < 90%)"; fi
if mountpoint -q /srv/cache && [[ $(pct ipcent /srv/cache) -lt 90 ]]; then ok "/srv/cache: inode освобождены ($(pct ipcent /srv/cache)%)"
else fail "/srv/cache: inode заняты на $(pct ipcent /srv/cache)% (нужно < 90%)"; fi

echo "Тикет 2. webapp"
if systemctl is-active --quiet webapp; then ok "webapp активен"; else fail "webapp не активен"; fi
if systemctl is-enabled --quiet webapp; then ok "webapp в автозапуске"; else fail "webapp не в автозапуске"; fi
if curl -fs --max-time 3 http://localhost:8080 | grep -q 'webapp OK'; then ok "http://localhost:8080 отвечает"
else fail "http://localhost:8080 не отвечает"; fi

echo "Тикет 3. Бэкап"
if [[ -x /usr/local/bin/backup.sh ]]; then ok "backup.sh исполняемый"; else fail "backup.sh не исполняемый"; fi
if [[ -f /var/log/backup.log ]] && [[ -n $(find /var/log/backup.log -mmin -5) ]]; then ok "backup.log обновлялся за последние 5 минут"
else fail "backup.log не обновлялся за последние 5 минут"; fi
if ls /var/backups/etc/etc-*.tar.gz >/dev/null 2>&1; then ok "архивы есть в /var/backups/etc"
else fail "архивов в /var/backups/etc нет"; fi

echo "Тикет 4. Нагрузка"
if pgrep -x report-gen >/dev/null; then fail "report-gen всё ещё работает"; else ok "report-gen не запущен"; fi
if grep -qsE '^[^#].*report-gen' /etc/cron.d/reports; then fail "cron всё ещё перезапускает report-gen"
else ok "cron больше не запускает report-gen"; fi

echo "Тикет 5. Стажёр"
if id intern >/dev/null 2>&1; then
  ok "пользователь intern существует"
  [[ $(getent passwd intern | cut -d: -f7) == */bash ]] && ok "оболочка bash" || fail "оболочка не bash"
  [[ -d /home/intern ]] && ok "домашний каталог есть" || fail "нет /home/intern"
  id -nG intern | grep -qw developers && ok "в группе developers" || fail "не в группе developers"
  id -nG intern | grep -qw sudo && ok "в группе sudo" || fail "не в группе sudo"
  ak=/home/intern/.ssh/authorized_keys
  if [[ -s $ak && $(stat -c %a "$ak") == 600 && $(stat -c %a /home/intern/.ssh) == 700 && $(stat -c %U "$ak") == intern ]]; then
    ok "authorized_keys на месте, права 600/700, владелец intern"
  else fail "authorized_keys: нет файла, неверные права или владелец"; fi
else
  fail "пользователя intern нет"
fi
if [[ $(stat -c %G /srv/project 2>/dev/null) == developers ]]; then ok "/srv/project: группа developers"
else fail "/srv/project: группа не developers"; fi
if [[ -g /srv/project ]]; then ok "/srv/project: установлен SGID"; else fail "/srv/project: нет SGID"; fi

echo "Бонус. healthcheck"
if [[ -x /usr/local/bin/healthcheck.sh ]]; then ok "healthcheck.sh есть и исполняемый"; else fail "healthcheck.sh нет или не исполняемый"; fi
if grep -rqs 'healthcheck.sh' /etc/cron.d /var/spool/cron/crontabs; then ok "healthcheck.sh стоит в cron"; else fail "healthcheck.sh не в cron"; fi

echo
echo "Итог: $pass из $total"
