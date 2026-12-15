#!/usr/bin/env bash
# Проверка лаборатории повторения 2. Запуск: sudo bash check.sh
export LC_ALL=C
[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
if ! ip netns exec client true 2>/dev/null || ! ip netns exec appsrv true 2>/dev/null; then
  echo "Нет машин client/appsrv. Лаборатория не развёрнута или ВМ перезагружали:"
  echo "sudo bash reset.sh && sudo bash break.sh"; exit 1
fi

pass=0; total=0
ok()   { echo "  ✅ $1"; pass=$((pass + 1)); total=$((total + 1)); }
fail() { echo "  ❌ $1"; total=$((total + 1)); }
cl()   { ip netns exec client "$@"; }
# Запрос от клиента мимо его /etc/hosts, чтобы тикеты проверялись независимо
site() { cl curl -s --max-time 3 --resolve shop.lab:80:10.50.0.1 "$@"; }

echo "Тикет 1. Имя"
addr=$(cl getent ahostsv4 shop.lab | awk 'NR == 1 {print $1}')
if [[ $addr == 10.50.0.1 ]]; then ok "client: shop.lab → 10.50.0.1"
else fail "client: shop.lab → ${addr:-не резолвится} (нужно 10.50.0.1)"; fi

echo "Тикет 2. Доступ к порту 80"
code=$(site -o /dev/null -w '%{http_code}' http://shop.lab/)
if [[ $code != 000 ]]; then ok "client получает HTTP-ответ с 10.50.0.1:80"
else fail "client не получает ответа с 10.50.0.1:80"; fi
if ufw status | grep -q '^Status: active'; then ok "ufw включён"
else fail "ufw выключен (отключить firewall — не решение)"; fi

echo "Тикет 3. Nginx и приложение"
if nginx -t -q 2>/dev/null; then ok "nginx -t без ошибок"; else fail "nginx -t находит ошибки"; fi
if curl -fs --max-time 3 --resolve shop.lab:80:127.0.0.1 http://shop.lab/ | grep -q 'shop OK'; then ok "Nginx отдаёт приложение shop"
else fail "Nginx не отдаёт приложение shop"; fi

echo "Тикет 4. Админка"
if cl curl -fs --max-time 3 http://10.50.0.1:9000/ | grep -q 'admin OK'; then ok "client открывает 10.50.0.1:9000"
else fail "client не открывает 10.50.0.1:9000"; fi
if systemctl is-active --quiet shop-admin; then ok "shop-admin активен"; else fail "shop-admin не активен"; fi

echo "Тикет 5. Маршрут"
if [[ -n $(ip -n appsrv route show default) ]]; then ok "appsrv: есть маршрут по умолчанию"
else fail "appsrv: нет маршрута по умолчанию"; fi
if ip netns exec appsrv ping -c 1 -W 2 10.50.0.1 >/dev/null 2>&1; then ok "appsrv: 10.50.0.1 доступен"
else fail "appsrv: 10.50.0.1 недоступен"; fi

echo "Всё вместе"
if cl curl -fs --max-time 3 http://shop.lab/ | grep -q 'shop OK'; then ok "client: http://shop.lab открывается"
else fail "client: http://shop.lab не открывается"; fi

echo "Бонус"
if [[ $(curl -s --max-time 3 --resolve shop.lab:80:127.0.0.1 http://shop.lab/static/logo.txt) == 'logo OK' ]]; then ok "/static/logo.txt отдаётся"
else fail "/static/logo.txt не отдаётся"; fi
nc=/usr/local/bin/netcheck.sh
if [[ -x $nc ]]; then
  ok "netcheck.sh есть и исполняемый"
  if cl timeout 20 "$nc" shop.lab 80 >/dev/null 2>&1; then ok "netcheck.sh shop.lab 80 → exit 0"
  else fail "netcheck.sh shop.lab 80 → должен вернуть 0"; fi
  if cl timeout 20 "$nc" shop.lab 81 >/dev/null 2>&1; then fail "netcheck.sh shop.lab 81 → должен вернуть не 0"
  else ok "netcheck.sh shop.lab 81 → exit не 0"; fi
else
  fail "netcheck.sh нет или не исполняемый"
fi

echo
echo "Итог: $pass из $total"
