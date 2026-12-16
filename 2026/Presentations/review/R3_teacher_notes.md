# Повторение 3. Ansible, Docker, PostgreSQL — заметки преподавателя

Слайды: `R3_Ansible_Docker_review.md` · Лаборатория: `lab3/setup.sh`, `lab3/check.sh`, `lab3/reset.sh`, `lab3/project/`

## Перед уроком (лучше за 30 минут)

1. Скопировать на каждую ВМ: `scp -r lab3 user@vm:~/`
2. Зайти **под пользователем студента** и выполнить `sudo bash ~/lab3/setup.sh`. Скрипт ставит Ansible и Docker, скачивает образы, кладёт проект в `~/shop-lab` и пробно собирает образ. Если заходите под другим пользователем, укажите студента явно: `sudo bash setup.sh ИМЯ`.
3. `sudo bash ~/lab3/check.sh` → должно быть **0 из 16**.

**Требования к ВМ:** Ubuntu 22.04/24.04, от 1 ГБ RAM (лучше 2), 3 ГБ свободного места, интернет, свободные порты 5000 и 8088. Занятия 1 и 2 не мешают. На Debian пакета `docker-compose-v2` может не быть: сначала поставьте Docker по инструкции docs.docker.com.

**Docker Hub** ограничивает число анонимных скачиваний с одного IP. Если все ВМ выходят через один адрес, не запускайте `setup.sh` в последнюю минуту.

**Ответы.** `setup.sh` и `project/` решений не содержат, их можно оставить на ВМ. Эти заметки студентам не давать.

**Пароль sudo.** Если sudo у студента с паролем, плейбук запускать с `-K`, иначе будет `Missing sudo password`.

## Тайминг

| Время | Блок | Подсказка |
|---|---|---|
| 0:00–0:10 | Входной квиз | Разобрать вопросы 3, 8 и 9 |
| 0:10–0:30 | Карта и шпаргалки | На Ansible больше времени: он был раньше |
| 0:30–1:00 | Тикеты 1–3 | По 10 минут |
| 1:00–1:40 | Тикеты 4–7 | По 10 минут |
| 1:40–1:55 | Разбор | Заполнить таблицу |
| 1:55–2:00 | Выходной квиз | |

В **1:00 переводите всех на Docker**, даже если Ansible не закончен: части независимы. Не хватает времени — бонус уходит домой, тикет 7 покажите на своём экране.

## Ответы на входной квиз

1. Агент не нужен. SSH, на сервере нужен Python.
2. Повторный запуск приводит к тому же состоянию и ничего лишнего не меняет.
3. Не выполнится. Handler вызывается только при `changed`, в конце play.
4. `command` запускает программу напрямую, `shell` — через оболочку, поэтому работают `|`, `>`, `&&`. Оба почти всегда дают `changed`. Специальные модули сначала проверяют текущее состояние.
5. `group_vars/web.yml` (или каталог `group_vars/web/`).
6. Образ — неизменяемый шаблон, контейнер — запущенный экземпляр с собственным записываемым слоем.
7. `docker logs` (а `docker ps -a` покажет exit code).
8. По имени сервиса, например `db:5432`.
9. `down`: named volumes остаются. `down -v`: удаляются вместе с данными.
10. Восстановить его, лучше в отдельную базу, и проверить данные.

## Решения тикетов

### Тикет 1. Группа и переменная

Две ошибки по очереди.

- `ansible-playbook site.yml` → `Could not match supplied host pattern, ignoring: web`, `skipping: no hosts matched`, пустой RECAP
- `ansible-inventory --graph` → группа `webservers`, а в плейбуке `hosts: web`
- Исправление 1: в `inventory.ini` переименовать группу в `[web]`
- Следом: `'site_port' is undefined` в задаче `deploy site config`
- `cat group_vars/web.yml` → переменная называется `http_port`
- Исправление 2: одно имя в обоих файлах, например `listen {{ http_port }};` в шаблоне

**Ловушка:** если исправить не inventory, а `hosts: webservers`, перестанет подключаться `group_vars/web.yml`, и неизвестными станут уже **все** переменные. Первой упадёт задача с `domain`. Тогда нужно переименовать и файл в `group_vars/webservers.yml`. Так тоже правильно.

**Подсказки:** (1) «Что в RECAP?» (2) «Как называется группа?» (3) «Сравни имена переменных в шаблоне и в group_vars».

### Тикет 2. Handler без notify

- `ls /etc/nginx/sites-enabled/` → конфиг есть; `ss -tln | grep 8088` → порт не слушается
- `roles/nginx/handlers/main.yml` есть, но в tasks нет `notify`
- Исправление: в задачу `deploy site config` добавить `notify: reload nginx`
- **Ловушка:** повторный запуск даёт `ok`, и handler не срабатывает: файл не менялся. Помогает вторая часть тикета: `app_env: prod` в `group_vars/web.yml` меняет файл → `changed` → `RUNNING HANDLER`
- Проверка: `curl -I http://shop.local:8088` → `X-Env: prod`. Код 502 нормален, приложение ещё не запущено

Обсудить: что было бы, если перезагрузить Nginx руками? Сейчас заработало бы, а при следующем изменении сломалось снова.

**Подсказки:** (1) «Nginx знает о новом файле?» (2) «Кто вызывает handler?» (3) «Задача `ok` или `changed`?»

### Тикет 3. Идемпотентность

- Второй запуск: `changed` у задачи `add site name to /etc/hosts`
- `grep shop.local /etc/hosts` → по строке на каждый запуск
- Исправление: заменить `shell` на

```yaml
- name: add site name to /etc/hosts
  lineinfile:
    path: /etc/hosts
    line: "127.0.0.1 {{ domain }}"
```

- Дубли `lineinfile` сам не уберёт: `sudo nano /etc/hosts`, оставить одну строку
- Проверка: плейбук два раза подряд, во второй `changed=0`

`check.sh` ищет `>>` в tasks, поэтому вариант «`shell` с условием `when`» он не примет. Объясните, почему модуль лучше.

**Подсказки:** (1) «Какая задача жёлтая?» (2) «Откуда `shell` знает, что строка уже есть?» (3) «Модуль начинается на `line`».

### Тикет 4. Контейнер app

Снова две ошибки по очереди.

- `sudo docker compose ps -a` → `app` в состоянии `Exited (2)`
- `sudo docker compose logs app` → `can't open file '/app/main.py'`
- Исправление 1: в Dockerfile `CMD ["python", "app.py"]`, затем `sudo docker compose up -d --build`
- Контейнер работает, но `curl localhost:5000` → `Connection reset by peer` или `Empty reply`
- `sudo docker compose logs app` → `Running on http://127.0.0.1:5000`
- Исправление 2: в `app.py` `host="0.0.0.0"`, снова `up -d --build`

**Ловушка:** забыли `--build` → запускается старый образ, «исправление не помогло».

**Подсказки:** (1) «Контейнер жив?» (2) «Что в логах?» (3) «На каком адресе слушает? Вспомни админку из занятия 2».

### Тикет 5. База по localhost

- `curl localhost:5000/orders` → 500
- `sudo docker compose logs app` → `connection to server at "localhost" ... port 5432 failed: Connection refused`
- Исправление: в `compose.yaml` `DB_HOST: db`, затем `sudo docker compose up -d`. Пересборка не нужна: изменилась только настройка
- Ещё 500 сразу после первого запуска? База инициализируется несколько секунд. `depends_on` не ждёт готовности

**Подсказки:** (1) «Что в логах app?» (2) «`localhost` для кого?» (3) «Как называется сервис базы?»

### Тикет 6. Volume не туда

- `sudo docker inspect $(sudo docker compose ps -q db) --format '{{json .Mounts}}'` → `pgdata` подключён в `/var/lib/postgres/data`, а данные лежат в анонимном volume с длинным именем
- Верный путь: `/var/lib/postgresql/data`
- Исправление: поправить путь в `compose.yaml`, `sudo docker compose up -d`, создать 2 заказа, `down`, `up -d`, проверить `/orders`
- Старые заказы после исправления исчезнут, и это ожидаемо: база теперь в другом volume

**Подсказки:** (1) «Где PostgreSQL хранит файлы?» (2) «Сравни путь со шпаргалкой по буквам» (3) «Что в Mounts?»

### Тикет 7. Backup и восстановление

Из каталога `~/shop-lab/app`:

```bash
sudo docker compose exec -T db pg_dump -U shop --clean --if-exists shop > ../backup/shop.sql
grep -A5 '^COPY public.orders' ../backup/shop.sql
sudo docker compose exec db psql -U shop shop -c 'DELETE FROM orders;'
curl localhost:5000/orders
sudo docker compose exec -T db psql -U shop shop < ../backup/shop.sql
curl localhost:5000/orders
```

- Без `--clean --if-exists` при восстановлении будут ошибки `already exists`, но строки всё равно вернутся. Хороший повод показать, зачем нужны эти ключи
- Если восстановить такой backup **без** предварительного `DELETE`, будет ошибка `duplicate key`
- Данные в дампе лежат в блоке `COPY`, а не `INSERT`, как сказано на слайде `2_sql.md`. `INSERT` получится с ключом `--inserts`

### Бонус. Dockerfile

`.dockerignore`:

```
*.bin
.git
__pycache__
```

`Dockerfile`:

```dockerfile
FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN useradd --no-create-home app
USER app

CMD ["python", "app.py"]
```

## Таблица для разбора

| Тикет | Симптом | Причина | Как не повторить |
|---|---|---|---|
| 1 | пустой RECAP, потом undefined | имена группы и переменной не совпали | `ansible-inventory --graph`, `--check` |
| 2 | конфиг есть, сайта нет | нет `notify` | handler для каждого конфига |
| 3 | всегда `changed` | `shell` с `>>` | модули вместо shell, второй запуск |
| 4 | Exited, потом reset | неверный `CMD`, bind на `127.0.0.1` | `logs` сразу после `up` |
| 5 | 500 на `/orders` | `DB_HOST: localhost` | имя сервиса |
| 6 | данные пропали | volume на неверном пути | проверять `down` → `up` |

Главная мысль: в тикетах 1, 2, 4 и 6 инструмент отработал без ошибки, а результата не было. «Команда прошла» и «работает» — разные вещи, проверять надо результат.

## Ответы на выходной квиз

1. Нет: handler вызывается только при `changed`.
2. `localhost` внутри контейнера — это сам контейнер, базы в нём нет. Нужно имя сервиса.
3. Контейнеры, сеть и volumes, включая именованные, то есть данные базы.

## После урока

`sudo bash reset.sh`. Он удаляет контейнеры, volumes и конфиг Nginx, а работу студента сохраняет в `~/shop-lab.old-ДАТА`. Ansible, Docker и Nginx остаются. Если студенты доделывают дома, откат не делать.
