#!/usr/bin/env bash
# Откат лаборатории повторения 4. Запуск: sudo bash reset.sh
# k3s и Docker не трогает. Клон студента сохраняет рядом: shop-deploy.old-ДАТА
[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
[[ -f /var/lib/lab4/owner ]] || { echo "Лаборатория не развёрнута, откатывать нечего."; exit 0; }
clone=$(cat /var/lib/lab4/clone)

echo "Мониторинг"
docker ps -aq --filter label=com.docker.compose.project=lab4-monitoring | xargs -r docker rm -fv >/dev/null
docker network ls -q --filter label=com.docker.compose.project=lab4-monitoring | xargs -r docker network rm >/dev/null

echo "Kubernetes: namespace lab4"
kubectl delete namespace lab4 --ignore-not-found --wait=false >/dev/null

echo "Репозитории"
rm -rf /srv/git/shop-deploy.git
rmdir /srv/git 2>/dev/null
if [[ -d $clone ]]; then
  old=$clone.old-$(date +%F_%H%M%S)
  mv "$clone" "$old" && echo "  клон студента сохранён: $old"
fi
rm -rf /var/lib/lab4
echo "Готово."
