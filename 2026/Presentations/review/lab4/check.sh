#!/usr/bin/env bash
# Проверка лаборатории повторения 4. Запуск: sudo bash check.sh
export LC_ALL=C
[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
REMOTE=/srv/git/shop-deploy.git
[[ -f /var/lib/lab4/owner ]] || { echo "Лаборатория не развёрнута: sudo bash setup.sh"; exit 1; }

pass=0; total=0
ok()   { echo "  ✅ $1"; pass=$((pass + 1)); total=$((total + 1)); }
fail() { echo "  ❌ $1"; total=$((total + 1)); }
rg()   { sudo -u "$(cat /var/lib/lab4/owner)" git -C "$REMOTE" "$@"; }
k()    { kubectl -n lab4 "$@" 2>/dev/null; }
json() { python3 -c "import json,sys; d=json.load(sys.stdin); $1" 2>/dev/null; }

echo "Git (что запушено в origin/main)"
if rg merge-base --is-ancestor feature/scale main 2>/dev/null; then ok "feature/scale влита в main"
else fail "feature/scale не влита в main"; fi
if rg grep -qE '^(<<<<<<<|>>>>>>>|=======$)' main -- 2>/dev/null; then fail "в main остались маркеры конфликта"
else ok "маркеров конфликта нет"; fi
if [[ $(rg show main:k8s/web.yaml 2>/dev/null | awk '$1 == "replicas:" {print $2}') == 3 ]]; then ok "web.yaml: replicas 3"
else fail "web.yaml: replicas не 3"; fi
if rg log main --format=%s | grep -q '^Revert "Unify service labels"'; then ok "коммит с поломкой отменён через git revert"
else fail "нет revert-коммита для поломки"; fi
if rg cat-file -e main:.env 2>/dev/null; then fail ".env всё ещё в репозитории"; else ok ".env удалён из репозитория"; fi
if rg show main:.gitignore 2>/dev/null | grep -qxE '/?\.env'; then ok ".env в .gitignore"; else fail ".env нет в .gitignore"; fi

echo "Kubernetes (namespace lab4)"
want=$(k get deploy web -o jsonpath='{.spec.replicas}'); ready=$(k get deploy web -o jsonpath='{.status.readyReplicas}')
if [[ -n $ready && $ready == "$want" ]]; then ok "web: готово $ready из $want"; else fail "web: готово ${ready:-0} из ${want:-?}"; fi
eps=$(k get endpoints web -o jsonpath='{.subsets[*].addresses[*].ip}')
if [[ -n $eps ]]; then ok "у Service web есть endpoints"; else fail "у Service web нет endpoints"; fi
cip=$(k get svc web -o jsonpath='{.spec.clusterIP}')
if [[ -n $cip ]] && curl -fs --max-time 3 "http://$cip/" | grep -q 'shop on k8s'; then ok "Service web отвечает"
else fail "Service web не отвечает"; fi
tip=$(kubectl -n kube-system get svc traefik -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
if [[ -n $tip ]]; then
  if curl -fs --max-time 3 -H 'Host: shop.lab4.local' "http://$tip/" | grep -q 'shop on k8s'; then ok "Ingress shop.lab4.local отвечает"
  else fail "Ingress shop.lab4.local не отвечает"; fi
fi
wr=$(k get deploy worker -o jsonpath='{.status.readyReplicas}')
oom=$(k get pods -l app=worker -o jsonpath='{.items[*].status.containerStatuses[*].lastState.terminated.reason}')
if [[ ${wr:-0} -ge 1 && $oom != *OOMKilled* ]]; then ok "worker работает без OOMKilled"
else fail "worker не готов или падает с OOMKilled"; fi
tmp=$(mktemp -d)
rg archive main k8s | tar -x -C "$tmp"
kubectl diff -f "$tmp/k8s" >/dev/null 2>&1; rc=$?
rm -rf "$tmp"
if [[ $rc == 0 ]]; then ok "кластер совпадает с main"; else fail "кластер не совпадает с main (забыли push или apply?)"; fi

echo "Мониторинг"
targets=$(curl -s --max-time 3 http://127.0.0.1:9090/api/v1/targets)
h=$(json 'print(*[t["health"] for t in d["data"]["activeTargets"] if t["labels"]["job"] == "node"])' <<<"$targets")
if [[ $h == up ]]; then ok "target node: up"; else fail "target node: ${h:-нет данных}"; fi
rules=$(curl -s --max-time 3 http://127.0.0.1:9090/api/v1/rules)
r=$(json '
r = [x for g in d["data"]["groups"] for x in g["rules"] if x.get("name") == "HighCPU"][0]
print(r["health"], int(r.get("duration", 0)), r["query"].replace(" ", ""))' <<<"$rules")
read -r health dur query <<<"$r"
if [[ $health == ok && $query == *rate\(node_cpu_seconds_total* && $query == *idle* ]]; then ok "HighCPU считает загрузку CPU через rate и idle"
else fail "HighCPU: выражение не считает загрузку CPU (или правило не загружено)"; fi
if [[ ${dur:-0} -ge 60 ]]; then ok "HighCPU: for не меньше 1m"; else fail "HighCPU: for меньше 1m или не задан"; fi

echo
echo "Итог: $pass из $total"
