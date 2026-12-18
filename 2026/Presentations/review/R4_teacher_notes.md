# Повторение 4. Git → CI → Kubernetes → Monitoring — заметки преподавателя

Слайды: `R4_GitOps_K8s_review.md` · Лаборатория: `lab4/setup.sh`, `lab4/check.sh`, `lab4/reset.sh`, `lab4/repo/`

## Перед уроком (лучше за 30 минут)

1. На ВМ должен работать k3s: `sudo kubectl get nodes` → `Ready`. Если k3s нет: `curl -sfL https://get.k3s.io | sh -` (1–2 минуты). Нужен и Docker с compose: он есть после лабы 3.
2. Скопировать на ВМ: `scp -r lab4 user@vm:~/`
3. Под пользователем студента: `sudo bash ~/lab4/setup.sh`. Скрипт создаёт «удалённый» репозиторий `/srv/git/shop-deploy.git` с историей, клон `~/shop-deploy`, применяет манифесты в namespace `lab4` и запускает Prometheus и node-exporter.
4. `sudo bash ~/lab4/check.sh` → **2 из 15** (зелёные: «маркеров конфликта нет» и «кластер совпадает с main»). Если в k3s отключён Traefik, проверок 14.
5. У студента должны быть заданы `git config --global user.name` и `user.email`. Если нет — пусть зададут в начале, это тоже повторение.

**Требования к ВМ:** 2 ГБ RAM и больше (k3s + Prometheus), порт 9090 свободен. Prometheus открывается в браузере на `http://IP-ВМ:9090`. Если порт закрыт firewall (после лабы 2 ufw включён), выполните `sudo bash ~/lab2/reset.sh` или `sudo ufw allow 9090/tcp`, либо пусть студенты используют `curl` на ВМ.

**Почему `sudo kubectl`:** так было на курсе с k3s. Если у студентов настроен `~/.kube/config`, можно без sudo.

**Ответы.** `setup.sh` и `repo/` решений не содержат. Эти заметки студентам не давать.

## Тайминг

| Время | Блок | Подсказка |
|---|---|---|
| 0:00–0:10 | Входной квиз | Разобрать вопросы 1, 3 и 8 |
| 0:10–0:20 | Путь изменения | Студенты сами называют, что может сломаться на каждом шаге |
| 0:20–0:40 | Git 1–3 | Git 2 до K8s обязателен: он чинит selector |
| 0:40–0:50 | CI на бумаге | В парах, потом быстро сверить |
| 0:50–1:30 | K8s 1–4 | K8s 4 независим: застрявшим давайте его |
| 1:30–1:45 | Monitoring 1–2 | Не успели — домой |
| 1:45–2:00 | Разбор, мост к проекту, выходной квиз | Мост к проекту не пропускать |

## Ответы на входной квиз

1. `revert` создаёт новый коммит, отменяющий изменения, история не меняется. `reset` двигает ветку назад и переписывает историю. С запушенной историей — только `revert`.
2. Две ветки изменили одни и те же строки. Git не знает, какой вариант оставить.
3. Нет: пароль остаётся в истории и в клонах у всех. Пароль нужно **сменить**. Чистка истории (`git filter-repo`) вторична.
4. `artifacts` — результат job (файлы), гарантированно передаётся следующим job. `cache` — для ускорения (зависимости), его может и не быть.
5. `needs` — запустить job сразу после указанных, не дожидаясь всей стадии. `when: manual` — job запускается кнопкой.
6. `kubectl describe pod`, раздел Events.
7. Readiness: готов ли принимать трафик, при провале Pod убирается из endpoints. Liveness: жив ли, при провале контейнер перезапускается.
8. Selector не совпадает с labels Pod; Pod не Ready; Pod нет вовсе.
9. Контейнер превысил лимит памяти и убит ядром. `resources.limits.memory`.
10. Условие должно держаться заданное время, тогда алерт перейдёт в firing. Защита от кратких всплесков.

## Решения: Git

Всё в `~/shop-deploy`.

### Git 1. Merge с конфликтом

```bash
git log --oneline --graph --all
git merge origin/feature/scale     # CONFLICT in k8s/web.yaml
git status
nano k8s/web.yaml                  # оставить replicas: 3, убрать маркеры
git add k8s/web.yaml
git commit                         # сообщение merge-коммита
git push
```

Конфликт: main поменял `replicas: 1 → 2`, ветка — `1 → 3` в той же строке.

### Git 2. Revert

```bash
git log --oneline -- k8s/service.yaml
git show <hash "Unify service labels">   # selector app: shop → app: shop-web
git revert <hash>
git push
```

Обсудить: почему не `reset` + `push --force` (у всех клонов история разойдётся). `git blame k8s/service.yaml` — тоже хороший путь. Если студент поправил selector руками, кластер заработает, но `check.sh` попросит revert: здесь отрабатываем именно его.

### Git 3. Секрет

```bash
git rm --cached .env
echo ".env" >> .gitignore
git add .gitignore
git commit -m "Stop tracking .env"
git push
```

Главное: пароль `Sup3rS3cret!` уже в истории, и его надо считать скомпрометированным. Правильная реакция — сменить пароль. Чистить историю (`git filter-repo`, BFG) можно, но это уже не спасает.

Порядок Git 1–3 любой.

## Решения: CI (на бумаге)

`ci/.gitlab-ci.yml`, 4 проблемы:

1. Стадии `deploy` нет в `stages` → `chosen stage does not exist`. Добавить `- deploy`.
2. `build` не передаёт `dist/` → в `test` его нет. Добавить в build `artifacts: paths: [dist/]`.
3. В test нет зависимостей, `pytest: not found`. Добавить `before_script: pip install -r requirements.txt pytest`. Можно `cache` для pip — хороший повод обсудить разницу с artifacts.
4. **Хуже всех:** `KUBE_TOKEN` прямо в файле. Перенести в Settings → CI/CD → Variables (masked, protected), из файла удалить, токен перевыпустить: он уже в истории.

Бонус для сильных: `deploy` без `needs`, ждёт всю стадию test — нормально. `when: manual` внутри `rules` — правильно.

## Решения: Kubernetes

Все исправления: правка файла → commit → push → `sudo kubectl apply -f k8s/`.

### K8s 1. Два статуса по очереди

- `sudo kubectl get pods -n lab4` → web: `ErrImagePull` / `ImagePullBackOff`
- `describe pod` → `nginx:1.27-alpnie: not found`
- Исправление 1: `image: nginx:1.27-alpine`
- Следом: `CreateContainerConfigError`, в Events `couldn't find key APP_MODE in ConfigMap lab4/shop-config`
- Исправление 2: в `web.yaml` `key: app_mode` (или переименовать ключ в ConfigMap)

### K8s 2. Readiness

- `READY 0/1`, в Events `Readiness probe failed: HTTP probe failed with statuscode: 404`
- `/healthz` у nginx нет
- Исправление: `path: /`

### K8s 3. targetPort

- После Git 2 и K8s 2 endpoints есть: `10.42.x.x:8080`. Порт 8080 виден прямо в endpoints, это подсказка
- `curl http://<CLUSTER-IP>` → refused (nginx слушает 80)
- Исправление: `targetPort: 80`
- Ingress: `sudo kubectl -n kube-system get svc traefik` → CLUSTER-IP, `curl -H 'Host: shop.lab4.local' http://<IP>` → `shop on k8s`

### K8s 4. OOMKilled

- `describe pod worker` → `Last State: Terminated, Reason: OOMKilled, Exit Code: 137`
- В коде worker держит в памяти 150 МБ, лимит 64Mi
- Исправление: `limits.memory: 256Mi`, `requests.memory: 192Mi`
- Обсудить: 137 = 128 + 9 (SIGKILL). Связь с занятием 1 (OOM Killer, `dmesg`)

Если студент поменял что-то через `kubectl edit`, проверка «кластер совпадает с main» покажет ❌. Это и есть урок про Git как источник правды.

## Решения: Monitoring

Из `~/shop-deploy/monitoring`.

### Monitoring 1. Target

- `localhost:9100` внутри контейнера Prometheus — сам Prometheus, node-exporter там нет
- Для job `prometheus` `localhost:9090` верно: это и есть сам Prometheus
- Исправление: `targets: ["node-exporter:9100"]`, затем `sudo docker compose restart prometheus`

### Monitoring 2. Алерт

```yaml
- alert: HighCPU
  expr: 100 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[1m])) * 100 > 80
  for: 1m
```

- `node_cpu_seconds_total` — counter: секунды с загрузки. Он почти сразу больше 80, поэтому алерт горит всегда
- Без `for` алерт сразу `firing`, минуя `pending`
- Проверка: `yes > /dev/null &` по числу ядер (`nproc`), через минуту `pending`, ещё через минуту `firing`. Потом `killall yes`
- После правки: `sudo docker compose restart prometheus`, затем commit и push

## Таблица для разбора

| Тикет | Симптом | Причина |
|---|---|---|
| Git 1 | CONFLICT | обе ветки меняли `replicas` |
| Git 2 | пустые endpoints | коммит поменял selector |
| Git 3 | пароль в репо | `.env` не в `.gitignore` |
| CI | красный pipeline | нет stage, нет artifacts, нет pytest, токен в файле |
| K8s 1 | ImagePullBackOff → CreateContainerConfigError | опечатка в теге, неверный ключ ConfigMap |
| K8s 2 | Running 0/1 | probe на `/healthz` |
| K8s 3 | refused | `targetPort: 8080` |
| K8s 4 | RESTARTS растёт | OOMKilled, лимит 64Mi |
| Mon 1 | target down | `localhost` в контейнере |
| Mon 2 | всегда firing | counter без `rate`, нет `for` |

Ответ на вопрос со слайда: `targetPort` — это ошибка `proxy_pass` и refused из занятия 2; OOMKilled — лимиты и OOM Killer из занятия 1; `localhost` в контейнере — занятие 3.

## Ответы на выходной квиз

1. У всех, кто уже забрал main, история разойдётся; их следующий push вернёт удалённые коммиты или упадёт. Можно потерять чужие коммиты.
2. `kubectl get pods` (Ready?) → `kubectl get endpoints` (есть ли адреса, какой порт) → `kubectl describe svc` / `curl` на ClusterIP. Затем selector, labels, targetPort.
3. Короткий всплеск поднимет людей ночью. Алерты, которые горят зря, перестают читать (alert fatigue).

## После урока

`sudo bash reset.sh`: удаляет namespace `lab4`, контейнеры мониторинга и «удалённый» репозиторий, клон студента сохраняет как `~/shop-deploy.old-ДАТА`. k3s и Docker остаются. Если студенты доделывают дома, откат не делать.
