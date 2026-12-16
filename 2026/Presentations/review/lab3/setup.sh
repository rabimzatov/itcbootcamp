#!/usr/bin/env bash
# Лаборатория повторения 3: «Проект достался по наследству» (Ansible, Docker, PostgreSQL).
# Ставит Ansible и Docker, кладёт проект с ошибками в ~/shop-lab.
# Запуск от пользователя студента: sudo bash setup.sh    Откат: sudo bash reset.sh
set -euo pipefail
export LC_ALL=C

STATE=/var/lib/lab3
SRC=$(cd "$(dirname "$0")" && pwd)/project

[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
[[ -d $SRC ]] || { echo "Рядом со скриптом нет каталога project/"; exit 1; }
if [[ -f $STATE/project ]]; then
  echo "Лаборатория уже развёрнута. Сначала: sudo bash reset.sh"; exit 1
fi
owner=${1:-${SUDO_USER:-root}}   # имя студента можно передать первым аргументом
home=$(getent passwd "$owner" | cut -d: -f6) || { echo "Нет пользователя $owner"; exit 1; }
dst=$home/shop-lab
[[ ! -e $dst ]] || { echo "$dst уже существует, уберите его"; exit 1; }
for port in 5000 8088; do
  busy=$(ss -Hltnp "sport = :$port")
  [[ -z $busy ]] || { echo "Порт $port уже занят:"; echo "$busy"; exit 1; }
done
free_mb=$(df --output=avail -m / | tail -1 | tr -d ' ')
(( free_mb > 3000 )) || { echo "Мало места на /: ${free_mb} МБ, нужно 3000"; exit 1; }

echo "[1/4] Пакеты (1-3 минуты)"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
pkgs=()
command -v ansible-playbook >/dev/null || pkgs+=(ansible)
command -v curl >/dev/null || pkgs+=(curl)
if ! command -v docker >/dev/null; then pkgs+=(docker.io docker-compose-v2 docker-buildx)
elif ! docker compose version >/dev/null 2>&1; then pkgs+=(docker-compose-v2); fi
if (( ${#pkgs[@]} )); then
  apt-get install -y -qq "${pkgs[@]}" >/dev/null ||
    { echo "Не удалось поставить: ${pkgs[*]}. Docker с плагином compose поставьте по docs.docker.com и повторите."; exit 1; }
fi
systemctl enable --now docker >/dev/null 2>&1
docker compose version >/dev/null

echo "[2/4] Образы"
docker pull -q postgres:15 >/dev/null
docker pull -q python:3.12-slim >/dev/null

echo "[3/4] Проект в $dst"
mkdir -p "$STATE"
echo "$dst" > "$STATE/project"
cp -r "$SRC" "$dst"
mkdir -p "$dst/backup"
dd if=/dev/urandom of="$dst/app/old-dump.bin" bs=1M count=50 status=none
chown -R "$owner:" "$dst"
# Копирование с Windows может добавить CRLF и лишний бит x
find "$dst" -type f ! -name '*.bin' -exec sed -i 's/\r$//' {} +
find "$dst" -type f -exec chmod 644 {} +
find "$dst" -type d -exec chmod 755 {} +

echo "[4/4] Пробная сборка образа"
(cd "$dst/app" && docker compose build -q) >/dev/null

echo
echo "Готово. Проект: $dst"
echo "Проверка прогресса: sudo bash check.sh"
