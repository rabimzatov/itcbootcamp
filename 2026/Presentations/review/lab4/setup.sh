#!/usr/bin/env bash
# Лаборатория повторения 4: Git → CI → Kubernetes → Monitoring.
# Нужны работающий k3s (sudo kubectl get nodes) и Docker с compose (есть после лабы 3).
# Создаёт «удалённый» репозиторий /srv/git/shop-deploy.git с историей,
# клон ~/shop-deploy, применяет манифесты в namespace lab4 и запускает мониторинг.
# Запуск от пользователя студента: sudo bash setup.sh    Откат: sudo bash reset.sh
set -euo pipefail
export LC_ALL=C

STATE=/var/lib/lab4
REMOTE=/srv/git/shop-deploy.git
SRC=$(cd "$(dirname "$0")" && pwd)/repo

[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
[[ -d $SRC ]] || { echo "Рядом со скриптом нет каталога repo/"; exit 1; }
[[ ! -f $STATE/owner ]] || { echo "Лаборатория уже развёрнута. Сначала: sudo bash reset.sh"; exit 1; }
owner=${1:-${SUDO_USER:-root}}
home=$(getent passwd "$owner" | cut -d: -f6) || { echo "Нет пользователя $owner"; exit 1; }
clone=$home/shop-deploy
[[ ! -e $clone && ! -e $REMOTE ]] || { echo "$clone или $REMOTE уже существует, уберите"; exit 1; }

command -v git >/dev/null || { apt-get update -qq && apt-get install -y -qq git >/dev/null; }
if ! kubectl get nodes >/dev/null 2>&1; then
  echo "kubectl не видит кластер. Установите k3s: curl -sfL https://get.k3s.io | sh -"; exit 1
fi
if kubectl get ns lab4 >/dev/null 2>&1; then echo "Namespace lab4 уже есть"; exit 1; fi
docker compose version >/dev/null 2>&1 || { echo "Нет Docker с compose (sudo bash ../lab3/setup.sh или docs.docker.com)"; exit 1; }
busy=$(ss -Hltnp 'sport = :9090')
[[ -z $busy ]] || { echo "Порт 9090 занят:"; echo "$busy"; exit 1; }

echo "[1/4] Образы"
docker pull -q prom/prometheus:v2.53.0 >/dev/null
docker pull -q prom/node-exporter:v1.8.1 >/dev/null
if command -v k3s >/dev/null; then
  k3s crictl pull nginx:1.27-alpine >/dev/null
  k3s crictl pull python:3.12-alpine >/dev/null
fi

echo "[2/4] Репозиторий с историей"
mkdir -p "$STATE" /srv/git
echo "$owner" > "$STATE/owner"
echo "$clone" > "$STATE/clone"
tmp=$(mktemp -d)
cp -r "$SRC/." "$tmp/"
find "$tmp" -type f -exec sed -i 's/\r$//' {} +
chown -R "$owner:" "$tmp"
as() { sudo -u "$owner" -H "$@"; }
g()  { local dt=$1; shift  # дата коммита, затем аргументы git
       as env GIT_AUTHOR_DATE="$dt" GIT_COMMITTER_DATE="$dt" \
         git -C "$tmp" -c user.name="Former Admin" -c user.email=admin@shop.lab "$@"; }
web=$tmp/k8s/web.yaml
d=2026-11-
g ${d}02T10:00 init -q -b main
g ${d}02T10:00 add -A -- . ':!monitoring'
g ${d}02T10:00 commit -q -m "Add shop manifests and CI"
g ${d}05T11:00 add -A
g ${d}05T11:00 commit -q -m "Add Prometheus and node-exporter"
g ${d}09T15:00 switch -q -c feature/scale
sed -i 's/^  replicas: 1$/  replicas: 3/' "$web"
g ${d}09T15:00 commit -q -a -m "Scale web to 3 replicas for the sale"
g ${d}09T15:00 switch -q main
sed -i 's/^  replicas: 1$/  replicas: 2/' "$web"
g ${d}10T09:30 commit -q -a -m "Run 2 web replicas"
sed -i 's/^    app: shop$/    app: shop-web/' "$tmp/k8s/service.yaml"
g ${d}12T18:40 commit -q -a -m "Unify service labels"
printf 'DB_HOST=db.shop.lab\nDB_USER=shop\nDB_PASSWORD=Sup3rS3cret!\n' > "$tmp/.env"
g ${d}13T20:15 add .env
g ${d}13T20:15 commit -q -m "Local settings for debugging"
git init -q --bare -b main "$REMOTE"
chown -R "$owner:" "$REMOTE"
as git -C "$tmp" push -q "$REMOTE" main feature/scale
as git clone -q "$REMOTE" "$clone"
rm -rf "$tmp"

echo "[3/4] Kubernetes: namespace lab4"
kubectl apply -f "$clone/k8s/" >/dev/null

echo "[4/4] Мониторинг"
(cd "$clone/monitoring" && docker compose up -d --quiet-pull) >/dev/null 2>&1

echo
echo "Готово. Репозиторий: $clone (origin: $REMOTE)"
as git config --global user.name >/dev/null || echo "Внимание: у $owner не задан git user.name, git commit попросит его задать."
echo "Проверка прогресса: sudo bash check.sh"
