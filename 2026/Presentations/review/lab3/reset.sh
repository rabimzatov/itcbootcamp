#!/usr/bin/env bash
# Откат лаборатории повторения 3. Запуск: sudo bash reset.sh
# Пакеты и базовые образы не удаляет. Работу студента сохраняет рядом: shop-lab.old-ДАТА
[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo bash $0"; exit 1; }
P=$(cat /var/lib/lab3/project 2>/dev/null)
[[ -n $P ]] || { echo "Лаборатория не развёрнута, откатывать нечего."; exit 0; }

echo "Контейнеры и volume проекта shop-lab"
docker ps -aq     --filter label=com.docker.compose.project=shop-lab | xargs -r docker rm -fv >/dev/null
docker volume ls -q --filter label=com.docker.compose.project=shop-lab | xargs -r docker volume rm >/dev/null
docker network ls -q --filter label=com.docker.compose.project=shop-lab | xargs -r docker network rm >/dev/null
docker image rm shop-lab-app >/dev/null 2>&1

echo "Nginx и /etc/hosts"
rm -f /etc/nginx/sites-enabled/shop-lab.conf
sed -i '/[[:space:]]shop\.local[[:space:]]*$/d' /etc/hosts
if command -v nginx >/dev/null && systemctl is-active --quiet nginx; then nginx -t -q && systemctl reload nginx; fi

echo "Проект"
if [[ -d $P ]]; then
  old=$P.old-$(date +%F_%H%M%S)
  mv "$P" "$old" && rm -f "$old/app/old-dump.bin" && echo "  работа студента сохранена: $old"
fi
rm -rf /var/lib/lab3
echo "Готово."
