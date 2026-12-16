#!/usr/bin/env bash
# Проверка лаборатории повторения 3. Запуск: sudo bash check.sh
export LC_ALL=C ANSIBLE_NOCOLOR=1
[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
P=$(cat /var/lib/lab3/project 2>/dev/null)
[[ -n $P && -d $P ]] || { echo "Лаборатория не развёрнута: sudo bash setup.sh"; exit 1; }

pass=0; total=0
ok()   { echo "  ✅ $1"; pass=$((pass + 1)); total=$((total + 1)); }
fail() { echo "  ❌ $1"; total=$((total + 1)); }
dc()   { docker compose -f "$P/app/compose.yaml" "$@" 2>/dev/null </dev/null; }
tasks=$P/ansible/roles/nginx/tasks/main.yml

# Прогон с --check ничего не меняет на сервере
recap=$(cd "$P/ansible" && ansible-playbook --check site.yml 2>/dev/null </dev/null | sed -n '/PLAY RECAP/,$p' | grep 'ok=')

echo "Тикет 1. Плейбук"
if [[ -n $recap ]] && ! grep -qE '(unreachable|failed)=[1-9]' <<<"$recap"; then ok "плейбук находит хост и проходит без ошибок"
else fail "плейбук не находит хост или падает"; fi
if [[ -f /etc/nginx/sites-enabled/shop-lab.conf ]]; then ok "конфиг сайта на сервере"
else fail "конфига сайта на сервере нет"; fi

echo "Тикет 2. Изменения доходят до Nginx"
if grep -qE '^[^#]*notify:' "$tasks"; then ok "задача вызывает handler"; else fail "handler никто не вызывает"; fi
env=$(curl -sI --max-time 5 -H 'Host: shop.local' http://127.0.0.1:8088/ | tr -d '\r' | awk 'tolower($1) == "x-env:" {print $2}')
if [[ $env == prod ]]; then ok "сайт отвечает на 8088, X-Env: prod"
else fail "на 8088 заголовок X-Env: ${env:-нет ответа} (нужно prod)"; fi

echo "Тикет 3. Идемпотентность"
n=$(grep -cE '^[^#]*[[:space:]]shop\.local([[:space:]]|$)' /etc/hosts)
if [[ $n == 1 ]]; then ok "shop.local в /etc/hosts один раз"; else fail "shop.local в /etc/hosts: $n раз (нужно 1)"; fi
if ! grep -qE '^[^#]*>>' "$tasks" && grep -q 'changed=0 ' <<<"$recap"; then ok "повторный запуск: changed=0"
else fail "повторный запуск снова что-то меняет"; fi

echo "Тикет 4. Контейнер app"
if [[ -n $(dc ps -q --status running app) ]]; then ok "контейнер app работает"; else fail "контейнер app не работает"; fi
if curl -s --max-time 5 http://127.0.0.1:5000/ | grep -q 'shop OK'; then ok "http://localhost:5000 отвечает"
else fail "http://localhost:5000 не отвечает"; fi

echo "Тикет 5. Приложение и база"
if curl -fs --max-time 8 http://127.0.0.1:5000/orders >/dev/null; then ok "/orders отвечает"
else fail "/orders не отвечает или отдаёт ошибку"; fi

echo "Тикет 6. Данные"
db=$(dc ps -q db)
vol=$([[ -n $db ]] && docker inspect "$db" --format '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql/data"}}{{.Name}}{{end}}{{end}}' 2>/dev/null)
if [[ -n $vol && ! $vol =~ ^[0-9a-f]{64}$ ]]; then ok "данные PostgreSQL в именованном volume ($vol)"
else fail "данные PostgreSQL не в именованном volume"; fi
rows=$(dc exec -T db psql -U shop -d shop -tAc 'SELECT count(*) FROM orders' | tr -dc '0-9')
if [[ ${rows:-0} -gt 0 ]]; then ok "в таблице orders есть заказы ($rows)"; else fail "таблица orders пустая или её нет"; fi

echo "Тикет 7. Backup"
if [[ -n $(sed -n '/^COPY public.orders/,/^\\\.$/p' "$P/backup/shop.sql" 2>/dev/null | sed '1d;$d') ]]; then ok "backup/shop.sql содержит заказы"
else fail "backup/shop.sql нет или в нём нет заказов"; fi

echo "Всё вместе"
if curl -fs --max-time 8 http://shop.local:8088/orders >/dev/null; then ok "Nginx → app → db: http://shop.local:8088/orders"
else fail "http://shop.local:8088/orders не отвечает"; fi

echo "Бонус. Dockerfile"
if [[ -n $(dc ps -q --status running app) ]] && ! dc exec -T app ls old-dump.bin >/dev/null; then ok "old-dump.bin не попал в образ"
else fail "old-dump.bin лежит в образе (или app не работает)"; fi
req=$(grep -nE '^COPY +(\./)?requirements.txt' "$P/app/Dockerfile" | head -1 | cut -d: -f1)
pip=$(grep -nE '^RUN .*pip install' "$P/app/Dockerfile" | head -1 | cut -d: -f1)
all=$(grep -nE '^COPY .*(\. +\.|app\.py)' "$P/app/Dockerfile" | head -1 | cut -d: -f1)
if [[ -n $req && -n $pip && -n $all ]] && (( req < pip && pip < all )); then ok "зависимости ставятся до копирования кода"
else fail "любое изменение кода переустанавливает зависимости"; fi
uid=$(dc exec -T app id -u | tr -dc '0-9')
if [[ -n $uid && $uid != 0 ]]; then ok "app работает не от root (uid $uid)"; else fail "app работает от root (или не работает)"; fi

echo
echo "Итог: $pass из $total"
