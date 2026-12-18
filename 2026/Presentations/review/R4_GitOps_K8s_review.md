---
marp: true
theme: default
class: lead
paginate: true
backgroundColor: #F4F1DE
color: #1D3557
---

# Повторение 4. Git → CI → Kubernetes → Monitoring

## «От коммита до алерта»

Проходим весь путь изменения:
репозиторий, pipeline, кластер, мониторинг

---

# План занятия

| Время | Что делаем |
|---|---|
| 0:00–0:10 | Входной квиз |
| 0:10–0:20 | Карта: путь изменения от коммита до продакшена |
| 0:20–0:40 | Git: конфликт, revert, секрет |
| 0:40–0:50 | CI: разбор сломанного pipeline на бумаге |
| 0:50–1:30 | Kubernetes: 4 тикета |
| 1:30–1:45 | Monitoring: 2 тикета |
| 1:45–2:00 | Разбор, выходной квиз, мост к финальному проекту |

---

# Входной квиз: Git и CI

Письменно, **без Google и без терминала**.

1. Чем `git revert` отличается от `git reset`? Что можно делать с запушенной историей?
2. Что такое merge conflict и когда он возникает?
3. Пароль попал в коммит и запушен. Достаточно ли удалить файл следующим коммитом?
4. Чем `artifacts` отличаются от `cache` в GitLab CI?
5. Что делают `needs` и `when: manual`?

---

# Входной квиз: Kubernetes и мониторинг

6. Pod в статусе `ImagePullBackOff`. Где смотреть причину?
7. Чем readiness probe отличается от liveness probe?
8. У Service пустые endpoints. Назовите две причины.
9. Что означает `OOMKilled`, и какое поле манифеста с ним связано?
10. Зачем в alert rule нужен `for`?

---

# Путь изменения

```
git commit → push → Merge Request → pipeline → kubectl apply
   → Deployment → ReplicaSet → Pod → Service → Ingress → пользователь
                                     ↓
                       Prometheus → alert → Alertmanager
```

На каждом шаге может сломаться своё.
Сегодня пройдём весь путь на одном репозитории.

---

# Шпаргалка: Git

```bash
git log --oneline --graph --all     # вся история и ветки
git log -p -- k8s/service.yaml      # кто и как менял файл
git blame k8s/service.yaml          # кто последним менял строку
git merge origin/feature/scale      # влить ветку
git status                          # что в конфликте
git revert <commit>                 # новый коммит, отменяющий старый
git rm --cached .env                # перестать отслеживать файл
```

- Конфликт: правим файл, убираем `<<<<<<<` `=======` `>>>>>>>`, затем `git add` и `git commit`
- Запушенную историю не переписываем: `revert`, а не `reset`

---

# Шпаргалка: GitLab CI

```yaml
stages: [build, test, deploy]   # каждый stage из job должен быть здесь

build:
  stage: build
  script: [make build]
  artifacts:
    paths: [dist/]              # передать файлы следующим job

deploy:
  stage: deploy
  needs: [build]
  when: manual
```

- `artifacts` — результат job для следующих job, `cache` — ускорение (зависимости)
- Секреты — в CI/CD Variables (masked, protected), не в репозитории

---

# Шпаргалка: kubectl

```bash
sudo kubectl get pods -n lab4 -o wide
sudo kubectl describe pod POD -n lab4     # Events внизу!
sudo kubectl logs POD -n lab4 --previous  # логи упавшего контейнера
sudo kubectl get events -n lab4 --sort-by=.lastTimestamp
sudo kubectl get endpoints -n lab4
sudo kubectl get pods -n lab4 --show-labels
sudo kubectl rollout status deploy/web -n lab4
```

- Сначала `get`, потом `describe`, потом `logs`
- Изменения — через файл в Git и `kubectl apply`, а не `kubectl edit`

---

# Статусы Pod: что они значат

| Статус | Что проверить |
|---|---|
| `ImagePullBackOff` | имя и тег образа, доступ к registry |
| `CreateContainerConfigError` | ConfigMap или Secret и их ключи |
| `CrashLoopBackOff` | `logs --previous`, команда, конфиг |
| `OOMKilled` | `resources.limits.memory` |
| `Running`, но `0/1 READY` | readiness probe |
| `Pending` | ресурсы узла, PVC, taints |

---

# Шпаргалка: Service и Ingress

```
Ingress (host, path) → Service (port) → targetPort → containerPort Pod
                          selector ↔ labels Pod
```

- `selector` Service должен совпадать с `labels` Pod
- `targetPort` — порт, на котором **слушает контейнер**
- В endpoints попадают только **Ready** Pod
- Пустые endpoints: не тот selector **или** Pod не готов

---

# Шпаргалка: Prometheus

```promql
up                                              # 1 — target доступен
rate(node_cpu_seconds_total{mode="idle"}[1m])   # доля простоя CPU в секунду
100 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[1m])) * 100
```

```yaml
- alert: HighCPU
  expr: <условие>
  for: 1m        # inactive → pending → firing
```

- `_total` — counter: только растёт, смотрим `rate()`
- Status → Targets: кто `down` и почему
- Внутри контейнера `localhost` — это сам контейнер

---

# Лаборатория: легенда

Вас взяли поддерживать shop. Всё в одном репозитории:

```bash
cd ~/shop-deploy      # клон, origin — /srv/git/shop-deploy.git
ls k8s/ monitoring/ ci/
```

Правила:
- **Источник правды — Git.** Правим файл → commit → push → `kubectl apply`
- `kubectl edit` и правки «на живую» не считаются
- Пишем на каждый тикет: **симптом → команда → причина → исправление**
- Проверка: `sudo bash check.sh`

---

# Git 1. «Неслитая ветка»

> В ветке `feature/scale` коллега увеличил число реплик web до 3:
> скоро распродажа. Влейте ветку в main.

Подумайте:
- Почему возник конфликт? Что менялось в main?
- Какое значение оставить? (По договорённости — 3)
- Что делать после правки файла?

Не забудьте `git push`.

---

# Git 2. «Кто сломал сервис?»

> Позавчера сайт работал. Сегодня у Service нет endpoints.
> С тех пор в main было несколько коммитов.

Подумайте:
- Какие коммиты меняли `k8s/service.yaml`?
- Что именно изменилось?
- Как отменить коммит, если он уже запушен и его видят все?

---

# Git 3. «Пароль в репозитории»

> Последний коммит добавил `.env` с паролем базы.

1. Уберите `.env` из репозитория, но оставьте файл у себя
2. Сделайте так, чтобы он больше не попал в коммит
3. Подумайте: пароль ещё виден в истории. Что делать с ним **на самом деле**?

---

# CI. «Pipeline красный»

Откройте `ci/.gitlab-ci.yml`. Вот что пишет GitLab:

```
jobs:deploy config: chosen stage does not exist; available stages are .pre, build, test, .post
```

После исправления первой ошибки:

```
$ ls dist/
ls: cannot access 'dist/': No such file or directory
```

```
$ pytest tests/
/bin/sh: 1: pytest: not found
```

Найдите **4** проблемы. Одна из них не ломает pipeline, но хуже остальных.

---

# K8s 1. «Pod не стартуют»

> `sudo kubectl get pods -n lab4` — всё красное.

Подумайте:
- Какой статус у Pod `web`? Что в Events?
- Исправили образ — статус сменился. О чём он теперь?
- Как называется ключ в ConfigMap и как — в Deployment?

---

# K8s 2. «Running, но не Ready»

> Pod `web` в статусе `Running`, но `READY 0/1`.

Подумайте:
- Кто решает, готов ли Pod?
- Что отвечает nginx по адресу из probe?
- Проверить изнутри: `sudo kubectl exec -n lab4 deploy/web -- wget -qO- localhost/healthz`

---

# K8s 3. «Endpoints есть, ответа нет»

> Git 2 сделан, Pod готовы, endpoints появились.
> `curl http://<CLUSTER-IP>` → `Connection refused`.

Подумайте:
- На какой порт Service отправляет трафик?
- На каком порту слушает nginx?
- Вспомните занятие 2: та же ошибка была с портом в `proxy_pass`

Проверка через Ingress: `curl -H 'Host: shop.lab4.local' http://<IP traefik>`

---

# K8s 4. «worker перезапускается»

> `RESTARTS` у Pod `worker` всё время растёт.

Подумайте:
- Что в `describe pod`: `Last State`, `Reason`, `Exit Code`?
- Сколько памяти нужно приложению? Смотрите логи и код
- Что правильнее: поднять лимит или переписать приложение?

---

# Monitoring 1. «Target down»

> `http://<IP ВМ>:9090` → Status → Targets: `node` в состоянии `DOWN`.

Подумайте:
- Почему `localhost:9090` у job `prometheus` работает, а `localhost:9100` — нет?
- Как Prometheus найдёт node-exporter в compose?
- После правки: `sudo docker compose restart prometheus`

---

# Monitoring 2. «Алерт горит всегда»

> Alerts: `HighCPU` в состоянии `FIRING`, хотя сервер простаивает.

Подумайте:
- Что за тип у `node_cpu_seconds_total`? Что значит `> 80` для него?
- Проверьте выражение в Graph, прежде чем писать в правило
- Почему алерт сразу `firing`, без `pending`?

Нагрузка для проверки: `yes > /dev/null &`, потом `kill %1`

---

# Разбор

| Тикет | Симптом | Команда, нашедшая причину | Исправление |
|---|---|---|---|
| Git 1–3 | ? | ? | ? |
| CI | ? | ? | ? |
| K8s 1–4 | ? | ? | ? |
| Mon 1–2 | ? | ? | ? |

Какая поломка из Kubernetes уже встречалась нам в Linux, сетях или Docker?

---

# Весь курс на одной схеме

| Тема | Где сегодня |
|---|---|
| Linux: процессы, лимиты памяти | OOMKilled |
| Сети: порты, refused | `targetPort` |
| DNS, имена | `node-exporter:9100`, Ingress host |
| Ansible: желаемое состояние | `kubectl apply` из Git |
| Docker: образы, теги | `ImagePullBackOff` |
| Git и CI | откуда берутся манифесты |
| Monitoring | как узнать о проблеме раньше пользователя |

---

# Мост к финальному проекту

Финальный проект — этот же путь, только ваш:

1. Приложение и Dockerfile
2. Репозиторий и pipeline: build → test → deploy
3. Манифесты: Deployment, Service, Ingress, ConfigMap/Secret, probes, resources
4. Мониторинг и хотя бы один осмысленный alert
5. README: как развернуть и как проверить

Сегодняшний `check.sh` — пример того, как проверять свою работу.

---

# Выходной квиз

1. Чем опасен `git push --force` в main после `git reset`?
2. Pod `Running`, но Service не отвечает. Ваши три команды по порядку?
3. Почему алерт без `for` — плохая идея?

---

# Домашнее задание

1. Добиться всех ✅ в `check.sh`
2. Исправить `ci/.gitlab-ci.yml` и запушить
3. Добавить alert `TargetDown` (`up == 0` дольше 1 минуты)
4. Набросать план финального проекта по пяти пунктам
   со слайда «Мост к финальному проекту»

Следующее занятие (по желанию): **пробное собеседование**
