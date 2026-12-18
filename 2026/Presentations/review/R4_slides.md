---
marp: true
theme: default
class: lead
paginate: true
backgroundColor: #F4F1DE
color: #1D3557
---

# От коммита до алерта

## Повторение: Git, CI/CD, Kubernetes, мониторинг

---

# О чём поговорим

1. **Git** — где живёт правда о проекте
2. **CI/CD** — как изменение проверяется и доставляется
3. **Kubernetes** — где и как работает приложение
4. **Мониторинг** — как узнать, что всё хорошо
5. **Весь путь целиком** и финальный проект

---

# Путь одного изменения

```
commit → push → Merge Request → pipeline
                                   ↓
                          образ в registry
                                   ↓
   Ingress → Service → Pod  ←  Deployment
                        ↓
              Prometheus → alert → человек
```

Каждая стрелка — место, где что-то может сломаться

---

# Часть 1. Git

## Источник правды

- Что изменилось, когда, кем и зачем
- В Git живёт не только код: Dockerfile, pipeline, манифесты, роли Ansible
- Если чего-то нет в Git, считайте, что этого нет

---

# Три состояния файла

```
рабочий каталог  →  staging  →  локальный репозиторий  →  remote
              git add     git commit              git push
```

```bash
git status      # где мы сейчас
git diff        # что изменено, но не добавлено
git log --oneline --graph --all
```

---

# Ветки и Merge Request

```
main      ●────●──────────────●──→
                \            /
feature          ●────●────●   ← Merge Request
```

- `main` всегда в рабочем состоянии
- Одна задача — одна короткая ветка
- Merge Request = обсуждение + проверка pipeline

---

# Конфликт слияния

```
<<<<<<< HEAD
  replicas: 2
=======
  replicas: 3
>>>>>>> feature/scale
```

1. Решить, какой вариант верный
2. Убрать маркеры
3. `git add` → `git commit`

---

# Merge и rebase

| | merge | rebase |
|---|---|---|
| История | как было на самом деле | ровная линия |
| Старые коммиты | не меняются | создаются заново |
| Где уместно | общие ветки | своя ветка до слияния |

**Правило:** не делаем rebase ветки, с которой работают другие

---

# Как отменить изменение

| Ситуация | Команда |
|---|---|
| Не добавлено в staging | `git restore file` |
| Добавлено, не закоммичено | `git restore --staged file` |
| Закоммичено, не запушено | `git reset --soft HEAD~1` |
| **Уже запушено** | `git revert <commit>` |

`revert` добавляет историю, `reset` её переписывает

---

# Секреты и Git

- Git помнит всё: удалённый файл остаётся в истории
- Секрет запушен → он **скомпрометирован** → меняем его
- `.env` — в `.gitignore` с первого дня
- Место секретов: CI/CD Variables, Vault, Kubernetes Secret

---

# Часть 2. CI/CD

| | Что значит |
|---|---|
| **CI** — Continuous Integration | каждое изменение собирается и проверяется |
| **CD** — Continuous Delivery | готово к выкладке, выкладка по кнопке |
| **CD** — Continuous Deployment | выкладка без участия человека |

---

# Из чего состоит pipeline

- **pipeline** — весь запуск целиком
- **stage** — этап, этапы идут по очереди
- **job** — задача, внутри этапа идут параллельно
- **runner** — машина, которая выполняет job

Каждая job начинает с чистого окружения

---

# Типичный pipeline

```yaml
stages: [test, build, deploy]

test:
  stage: test
  image: python:3.12-slim
  script:
    - pip install -r requirements.txt pytest
    - pytest

build:
  stage: build
  script:
    - docker build -t $IMAGE:$CI_COMMIT_SHORT_SHA .
    - docker push $IMAGE:$CI_COMMIT_SHORT_SHA
```

---

# Artifacts и cache

| | artifacts | cache |
|---|---|---|
| Зачем | передать результат дальше | ускорить повторный запуск |
| Пример | собранный `dist/` | скачанные пакеты pip |
| Если пропадёт | следующая job упадёт | просто будет медленнее |

---

# Когда и в каком порядке запускать

```yaml
deploy:
  stage: deploy
  needs: [build]
  script:
    - kubectl set image deployment/web web=$IMAGE:$CI_COMMIT_SHORT_SHA
    - kubectl rollout status deployment/web
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: manual
```

- `rules` — при каком условии, `needs` — после чего, `manual` — по кнопке

---

# Pipeline красный: как читать

1. Какая **job** упала первой?
2. Какая **команда** в ней была последней?
3. Что написано **прямо над** `Job failed`?
4. В каком **окружении** она работала: образ, переменные, файлы?

`Retry` помогает от сбоя сети, но не от ошибки в коде

---

# Часть 3. Kubernetes

## Желаемое состояние

```
описали → сравнил → исправил → сравнил → исправил …
```

- Мы говорим **что** должно быть, а не **как** это сделать
- Контроллеры постоянно сверяют желаемое с реальным
- Отсюда self-healing: удалили Pod — появился новый

---

# Архитектура кластера

| Control plane | Worker node |
|---|---|
| **API Server** — единственный вход | **kubelet** — запускает Pod |
| **etcd** — память кластера | **container runtime** — контейнеры |
| **Scheduler** — выбирает узел | **kube-proxy** — сеть для Service |
| **Controller Manager** — сверяет состояние | |

---

# Что происходит после `kubectl apply`

1. `kubectl` отправляет манифест в **API Server**
2. Объект сохраняется в **etcd**
3. Контроллеры создают **ReplicaSet**, затем **Pod**
4. **Scheduler** назначает Pod узел
5. **kubelet** скачивает образ и запускает контейнер
6. Pod готов → его адрес попадает в **Service**

---

# Pod, ReplicaSet, Deployment

```
Deployment          версия приложения и обновления
   └─ ReplicaSet    нужное число копий
        └─ Pod      один или несколько контейнеров
```

- Pod временный: новый Pod — новое имя и новый IP
- Руками создаём Deployment, остальное он создаёт сам

---

# Обновление и откат

```bash
kubectl set image deployment/web web=shop:v2
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl rollout undo deployment/web
```

- Rolling update: новые Pod появляются, старые уходят постепенно
- Новая версия не стала Ready → обновление останавливается
- Старый ReplicaSet остаётся, поэтому откат быстрый

---

# Не только Deployment

| Объект | Для чего |
|---|---|
| **Deployment** | приложения без состояния |
| **StatefulSet** | базы данных: постоянное имя и свой диск |
| **DaemonSet** | по одному Pod на узел: агенты, логи, метрики |
| **Job** | выполнить один раз: миграция |
| **CronJob** | по расписанию: backup |

---

# Labels и selectors

```yaml
# Deployment: метка на Pod      # Service: кого искать
template:                       spec:
  metadata:                       selector:
    labels:                         app: web
      app: web
```

- Объекты в Kubernetes связаны **метками**, а не именами
- Опечатка в метке — ошибки нет, связи тоже нет

---

# Service

```
клиент → Service (port) → targetPort → Pod
```

- Постоянный адрес перед временными Pod
- В endpoints попадают только **готовые** Pod
- `ClusterIP` — внутри, `NodePort` — порт узла, `LoadBalancer` — внешний адрес

```bash
kubectl get endpoints web
```

---

# DNS и Ingress

```
браузер → Ingress Controller → Service → Pod
          (домен и путь)
```

- Внутри кластера: `service.namespace.svc.cluster.local`
- Ingress — правила для HTTP: домен, путь, TLS
- Работает правило только вместе с **Ingress Controller** (в k3s это Traefik)

---

# ConfigMap и Secret

- Один образ — разные настройки для dev и prod
- **ConfigMap** — обычные настройки, **Secret** — пароли и токены
- base64 — это **не шифрование**
- Передаём как переменные окружения или как файлы
- Изменили переменные → нужен `kubectl rollout restart`

---

# Хранилище

```
Pod → PVC (заявка) → PV (сам том) → диск
                      ↑
                 StorageClass создаёт том сам
```

- `emptyDir` живёт, пока жив Pod
- PVC переживает пересоздание Pod
- Том — не backup

---

# Probes: жив, готов, запустился

| Probe | Вопрос | Если нет |
|---|---|---|
| **liveness** | приложение живо? | контейнер перезапускают |
| **readiness** | готово принимать трафик? | Pod убирают из Service |
| **startup** | уже запустилось? | остальные probes ждут |

`Running` не значит «работает»

---

# Requests и limits

| | requests | limits |
|---|---|---|
| Смысл | сколько нужно | больше нельзя |
| Кто использует | Scheduler при выборе узла | ядро Linux при работе |
| CPU сверх лимита | — | замедление |
| Память сверх лимита | — | `OOMKilled`, код 137 |

---

# HPA и Helm

**HPA** — число Pod по нагрузке
- загрузка CPU считается от `requests`
- нужен Metrics Server

**Helm** — манифесты как пакет
- chart — шаблон, values — настройки, release — установленная копия
- `helm upgrade`, `helm rollback`

---

# Размещение и доступ

| Инструмент | На какой вопрос отвечает |
|---|---|
| **Taints и tolerations** | кого узел **не пускает** |
| **Affinity** | куда Pod **хочет** или обязан попасть |
| **RBAC** | кто и что может делать **в API** |
| **NetworkPolicy** | какой Pod с каким может говорить |

По умолчанию все Pod видят друг друга

---

# О чём говорит статус Pod

| Статус | Куда смотреть |
|---|---|
| `Pending` | ресурсы узлов, taints, PVC |
| `ImagePullBackOff` | имя и тег образа, доступ к registry |
| `CreateContainerConfigError` | ConfigMap, Secret и их ключи |
| `CrashLoopBackOff` | `logs --previous` |
| `OOMKilled` | лимит памяти |
| `Running`, `0/1` | readiness probe |

---

# Диагностика: от Pod наружу

```bash
kubectl get pods -o wide          # 1. статус
kubectl describe pod POD          # 2. Events внизу
kubectl logs POD --previous       # 3. что сказало приложение
kubectl get endpoints SERVICE     # 4. есть ли кому отвечать
kubectl describe ingress NAME     # 5. куда ведёт домен
```

Исправляем файл в Git, а не `kubectl edit`

---

# Часть 4. Мониторинг

| | На какой вопрос отвечает |
|---|---|
| **Метрики** | что происходит и насколько сильно? |
| **Логи** | что именно случилось? |
| **Алерты** | кому и когда об этом сказать? |

Без мониторинга о поломке сообщает пользователь

---

# Как работает Prometheus

```
node-exporter  ←┐
cAdvisor       ←┼── Prometheus ──→ Grafana
приложение     ←┘   (раз в 15 с)  ──→ Alertmanager
   /metrics
```

- **Pull:** Prometheus сам приходит за метриками
- **Target** — адрес, который он опрашивает
- `up == 0` — target не отвечает

---

# Counter и gauge

| | counter | gauge |
|---|---|---|
| Поведение | только растёт | вверх и вниз |
| Похоже на | пробег автомобиля | спидометр |
| Пример | число запросов, секунды CPU | память, температура |
| Как смотреть | через `rate()` | как есть |

---

# Читаем запрос по частям

```promql
100 - avg by (instance) (
        rate(node_cpu_seconds_total{mode="idle"}[5m])
      ) * 100
```

1. `{mode="idle"}` — только время простоя
2. `rate(...[5m])` — доля простоя за 5 минут
3. `avg by (instance)` — среднее по ядрам сервера
4. `100 - … * 100` — загрузка в процентах

---

# Grafana

- Grafana **показывает**, Prometheus **хранит**
- Data source → dashboard → panel
- Хороший dashboard отвечает на один вопрос: «всё в порядке?»
- В контейнере адрес Prometheus — `http://prometheus:9090`, а не `localhost`

---

# От правила до сообщения

```yaml
- alert: HighCPU
  expr: <загрузка CPU> > 80
  for: 5m
  labels:
    severity: warning
```

```
inactive → pending → firing → Alertmanager → Telegram
           (ждём for)
```

Prometheus находит проблему, Alertmanager сообщает людям

---

# Какой алерт хороший

- Требует **действия** прямо сейчас
- Говорит, **что** сломалось и **где**
- Не срабатывает от короткого всплеска
- `warning` — посмотреть сегодня, `critical` — вставать сейчас

Много лишних алертов → их перестают читать (alert fatigue)

---

# Весь путь на одном примере

1. Разработчик поменял настройку → Merge Request
2. Pipeline зелёный → образ → выкладка
3. Новые Pod не проходят readiness → обновление остановилось
4. Алерт: «web: доступны не все копии»
5. `get pods` → `describe` → `logs` → опечатка в имени ключа
6. `git revert` → pipeline → всё снова работает

---

# Одна идея — разные инструменты

| Идея | Где встречали |
|---|---|
| Процесс и его лимиты | Linux → Docker → OOMKilled |
| Адрес и порт | `ss` → `proxy_pass` → `targetPort` |
| Имя вместо IP | `/etc/hosts` → compose → Service |
| Желаемое состояние | Ansible → Deployment |
| Данные отдельно | диск → volume → PVC |
| Автозапуск | systemd → `--restart` → Deployment |

---

# Финальный проект — тот же путь

1. Приложение и **Dockerfile**
2. Репозиторий и **pipeline**: test → build → deploy
3. **Манифесты**: Deployment, Service, Ingress, ConfigMap, Secret, probes, resources
4. **Мониторинг** и один осмысленный алерт
5. **README**: как развернуть и как проверить

Сначала простая версия от начала до конца, потом улучшения

---

# Главное

- Правда — в Git
- Проверяет и выкладывает — pipeline
- Описываем **что**, а не **как**
- Читаем ошибку, потом чиним
- «Команда прошла» ≠ «работает»

## Спасибо! Вопросы?
