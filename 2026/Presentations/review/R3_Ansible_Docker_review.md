---
marp: true
theme: default
class: lead
paginate: true
backgroundColor: #F4F1DE
color: #1D3557
---

# Повторение 3. Ansible, Docker, PostgreSQL

## «Проект достался по наследству»

Чужой код, чужие ошибки —
доводим проект до рабочего состояния

---

# План занятия

| Время | Что делаем |
|---|---|
| 0:00–0:10 | Входной квиз — без подсказок |
| 0:10–0:30 | Карта модулей и шпаргалки |
| 0:30–1:00 | Лаборатория, часть 1: Ansible |
| 1:00–1:40 | Лаборатория, часть 2: Docker и PostgreSQL |
| 1:40–1:55 | Разбор |
| 1:55–2:00 | Выходной квиз и домашнее задание |

---

# Входной квиз: Ansible

Письменно, **без Google и без терминала**.

1. Нужен ли агент на серверах, которыми управляет Ansible? Как он к ним подключается?
2. Что такое идемпотентность?
3. Когда выполняется handler, если задача вернула `ok`, а не `changed`?
4. Чем `command` отличается от `shell`? Почему лучше `apt`, `copy`, `lineinfile`?
5. Где лежат переменные для группы `web`?

---

# Входной квиз: Docker и БД

6. Чем образ отличается от контейнера?
7. Контейнер запустился и сразу завершился. Ваша первая команда?
8. Два контейнера в одном compose. По какому адресу приложение найдёт базу?
9. Что станет с данными после `docker compose down`? А после `down -v`?
10. Как проверить, что backup базы действительно рабочий?

---

# Карта модулей

Вспоминаем вместе: главное понятие и 2–3 команды.

| Ansible | Docker и БД |
|---|---|
| inventory и группы | образ, слой, Dockerfile |
| ad-hoc, модули | контейнер и его жизнь |
| playbook, become | сети и порты |
| переменные, templates | volumes |
| handlers, roles | compose |
| идемпотентность | pg_dump и восстановление |

Сначала вспоминаете вы, потом открываем шпаргалку.

---

# Шпаргалка: запуск Ansible

```bash
ansible-inventory --graph             # группы и хосты
ansible web -m ping                   # есть ли связь
ansible-playbook site.yml --syntax-check
ansible-playbook site.yml --check --diff   # что изменится
ansible-playbook site.yml -K          # спросить пароль sudo
ansible web -m setup                  # facts
```

- `ok` — уже как надо, `changed` — изменил, `failed` — ошибка
- `skipped` — не подошло условие или пропущено в `--check`
- `-v`, `-vvv` — больше подробностей

---

# Шпаргалка: роль

```
ansible/
├── inventory.ini          # [web] и хосты
├── group_vars/web.yml     # переменные группы web
├── site.yml               # hosts: web, roles: nginx
└── roles/nginx/
    ├── tasks/main.yml
    ├── handlers/main.yml
    └── templates/shop.conf.j2
```

Имя группы должно совпадать в **трёх** местах:
inventory, `hosts:` в плейбуке и имя файла в `group_vars/`.

---

# Шпаргалка: template и handler

```yaml
# tasks/main.yml
- name: deploy config
  template:
    src: shop.conf.j2
    dest: /etc/nginx/sites-enabled/shop.conf
  notify: reload nginx

# handlers/main.yml
- name: reload nginx
  service:
    name: nginx
    state: reloaded
```

- Handler срабатывает в конце play и **только при `changed`**
- Имя в `notify` и имя handler должны совпадать

---

# Шпаргалка: образы и контейнеры

```bash
docker ps -a                 # включая завершённые
docker logs NAME             # почему упал
docker exec -it NAME sh      # зайти внутрь
docker inspect NAME          # сеть, volumes, exit code
docker build -t app:v1 .
docker history app:v1        # слои и их размер
```

- Контейнер живёт, пока жив его главный процесс
- Порядок слоёв: сначала то, что меняется редко (зависимости), потом код
- `.dockerignore` — что не отправлять в сборку

---

# Шпаргалка: сеть и данные в Docker

- Внутри контейнера `localhost` — это **сам контейнер**
- В compose сервисы находят друг друга **по имени сервиса**
- `ports: "8088:5000"` — порт хоста : порт контейнера
- Приложение должно слушать `0.0.0.0`, а не `127.0.0.1`

```yaml
volumes:
  - ./html:/usr/share/nginx/html        # bind mount
  - pgdata:/var/lib/postgresql/data     # named volume
```

Путь справа важен: volume сохраняет только то, что пишется **в него**.

---

# Шпаргалка: compose и PostgreSQL

```bash
docker compose up -d --build     # пересобрать и запустить
docker compose ps -a
docker compose logs app
docker compose down              # контейнеры удалены, named volumes остались
docker compose down -v           # удалены и данные!
docker compose exec db psql -U shop shop
```

```bash
docker compose exec -T db pg_dump -U shop shop > shop.sql
docker compose exec -T db psql -U shop shop < shop.sql
```

`-T` нужен, когда перенаправляем ввод или вывод.

---

# Лаборатория: легенда

Разработчик уволился. Остался проект `~/shop-lab`:

```
клиент → Nginx :8088 → app (Flask) :5000 → db (PostgreSQL)
         └ Ansible ┘   └──────── Docker Compose ────────┘
```

- `ansible/` — роль, которая настраивает Nginx
- `app/` — приложение, Dockerfile, compose
- `backup/` — пустой каталог, и это тоже проблема

Ни одна часть не работает. Чиним **сам проект**, а не только сервер.

---

# Лаборатория: правила

- Работаем в парах, печатаем по очереди
- Сначала читаем **текст ошибки**, потом код
- `/etc/nginx` руками не правим: только через Ansible
- На каждый тикет: **симптом → команда → причина → исправление**
- Плейбук запускаем из `~/shop-lab/ansible`,
  Docker — из `~/shop-lab/app` через `sudo`
- Проверка: `sudo bash check.sh`

---

# Тикет 1. «Плейбук ничего не делает»

> `ansible-playbook site.yml` завершается без единой красной строки.
> Но на сервере ничего не появилось.

Подумайте:
- Что написано в `PLAY RECAP`? А в предупреждениях?
- Что показывает `ansible-inventory --graph`?
- Починили, а теперь плейбук падает? Прочитайте ошибку: чего не хватает шаблону?

---

# Тикет 2. «Конфиг на месте, а сайта нет»

> Плейбук зелёный, файл конфига на сервере есть, `nginx -t` доволен.
> Но `curl http://shop.local:8088` не отвечает.
>
> И ещё: это продакшен. Заголовок `X-Env` должен быть `prod`.

Подумайте:
- Когда Nginx перечитывает конфиги?
- Кто должен ему об этом сказать?
- Handler добавлен, но не сработал? В каком случае он вызывается?

Проверка: `curl -I http://shop.local:8088` (502 пока нормально)

---

# Тикет 3. «Плейбук каждый раз что-то меняет»

> Запускаем второй раз подряд — снова `changed=1`.
> Загляните в `/etc/hosts`.

Подумайте:
- Какая задача всегда `changed`?
- Почему Ansible не понимает, что всё уже сделано?
- Каким модулем это сделать правильно?

Лишние строки в `/etc/hosts` уберите. Цель: `changed=0`.

---

# Тикет 4. «Контейнер не живёт»

> `sudo docker compose up -d` прошёл успешно.
> `curl http://localhost:5000` не отвечает.

Подумайте:
- Что показывает `docker compose ps -a`?
- Что в логах?
- Контейнер уже работает, а ответа всё равно нет?
  Вспомните занятие 2: на каком адресе слушает приложение?

Изменили код или Dockerfile → `up -d --build`

---

# Тикет 5. «Главная работает, заказы — нет»

> `curl http://localhost:5000` → `shop OK`
> `curl http://localhost:5000/orders` → ошибка 500

Подумайте:
- К какому адресу подключается приложение?
- Что такое `localhost` **внутри** контейнера `app`?

Создать заказ: `curl -d item=book http://localhost:5000/orders`

---

# Тикет 6. «Заказы пропали»

> Создали заказы, сделали `docker compose down`, потом `up -d`.
> Список заказов пустой. Но volume же описан!

Подумайте:
- Где PostgreSQL хранит данные?
- Куда подключён volume?
- Что покажет `docker inspect` в разделе `Mounts`?

После исправления создайте 2 заказа и проверьте `down` → `up -d`.

---

# Тикет 7. «DELETE без WHERE»

1. Сделайте backup в `~/shop-lab/backup/shop.sql`
2. Откройте его и найдите свои заказы
3. Устройте аварию:
   `DELETE FROM orders;`
4. Восстановите данные и проверьте `/orders`

Подумайте:
- Почему backup не должен лежать в том же контейнере?
- Почему без шага 4 нельзя считать, что backup есть?

---

# Бонус. «Образ на диете»

> Собирается долго, весит много, работает от root.

1. `old-dump.bin` не должен попадать в образ
2. Изменение `app.py` не должно заново ставить зависимости
3. Приложение должно работать не от root

Сравните до и после: `docker images`, время `docker compose build`.

---

# Разбор

| Тикет | Симптом | Причина | Как не повторить |
|---|---|---|---|
| 1 | ? | ? | ? |
| 2 | ? | ? | ? |
| 3 | ? | ? | ? |
| 4 | ? | ? | ? |
| 5 | ? | ? | ? |
| 6 | ? | ? | ? |

Где инструмент сказал «успешно», хотя ничего не работало?

---

# Где это пригодится дальше

| Сегодня | Kubernetes |
|---|---|
| желаемое состояние в Ansible | манифест и контроллеры |
| имя группы не совпало → хостов нет | selector не совпал → endpoints нет |
| template + переменные | ConfigMap, Secret |
| контейнер сразу завершился | CrashLoopBackOff |
| имя сервиса в compose | Service и CoreDNS |
| named volume | PVC |
| `docker compose up` | `kubectl apply` |

---

# Выходной квиз

1. Вы добавили `notify`, запустили плейбук, все задачи `ok`. Сработает ли handler?
2. Приложение в контейнере подключается к `localhost:5432` и получает `Connection refused`, хотя база запущена. Почему?
3. Что удаляет `docker compose down -v`?

---

# Домашнее задание

1. Добиться всех ✅ в `check.sh`, включая бонус
2. Написать роль `backup`: скрипт с `pg_dump` и cron раз в сутки.
   Второй запуск плейбука должен дать `changed=0`
3. Повторить Git и GitLab CI, основные объекты Kubernetes
   и Prometheus

Следующее занятие: **Git → CI → Kubernetes → Monitoring**
