# Аудит учебных материалов DevOps Bootcamp — этап 1: фактическая программа

> Дата аудита: 2026-11-20
> Объект: `2026/Presentations/` (все `*.md`, рекурсивно; вложенных папок с материалами нет)
> Метод: разбор заголовков всех слайдов, блоков кода, конфигураций, практик и ссылок между уроками («на следующем уроке», «что уже умеем», внутренняя нумерация). Выводы сделаны по содержимому, а не по именам файлов.
> Исходные файлы не изменялись.

**Шкала глубины:**
- **Подробно** — отдельный урок или большой блок, есть теория, рабочие команды или манифесты и разбор ошибок.
- **Базово** — несколько слайдов с объяснением и примером.
- **Поверхностно** — 1–2 слайда или упоминание без практики.

**Практика:** ✅ есть рабочие команды или конфиги для выполнения · ◐ только «мысленная» практика или заглушки · ✗ нет.

---

## 1. Общая статистика

| Показатель | Значение |
|---|---|
| Markdown-файлов в директории | **72** (вложенных папок с `.md` нет) |
| Уникальных презентаций | **71** (`14_k8s.md` и `14_k8s (2).md` — один урок в двух вариантах) |
| Объём | 39 645 строк, ≈ 747 КБ |
| Слайдов (оценка по разделителям `---`) | ≈ 2 750 |
| Формат | 70 файлов — Marp; 1 — Quarto/reveal.js (`14_k8s (2).md`); 1 — Markdown без front matter (`20_k8s_recap.md`) |
| Файлов с несовпадением имени и содержания | 1 явный (`32_Ansible.md` — это урок Docker) |
| Ссылок на локальные изображения | 35, **ни одного файла изображения в директории нет** |

### Распределение по направлениям (по фактическому содержанию)

| Направление | Файлов | Строк | Доля объёма | Файлы |
|---|---:|---:|---:|---|
| Kubernetes | 21 (20 уникальных) | 16 794 | 42 % | `1_k8s` … `19_k8s`, `14_k8s (2)`, `20_k8s_recap` |
| Linux | 15 | 5 982 | 15 % | `2_Linux`, `4_Linux` … `16_Linux`, `10_5_Linux` |
| Ansible | 8 | 4 511 | 11 % | `24_Ansible` … `31_Ansible` |
| Docker | 8 | 3 392 | 9 % | `1,2,4–8_Docker` + **`32_Ansible`** |
| Git и CI/CD | 7 | 3 018 | 8 % | `1_git_cicd`, `1_1_git_cicd`, `2–6_git_cicd` |
| Networking | 7 | 2 788 | 7 % | `17_Network` … `23_Network` |
| Monitoring | 3 | 2 198 | 6 % | `1–3_monitoring` |
| Базы данных | 2 | 667 | 2 % | `1_sql`, `2_sql` |
| Разное (DevOps-практики) | 1 | 295 | 1 % | `1_DevOps_additional` |

### Материалы за пределами директории (в аудит не вошли)

В `../../` (то есть в `ITC/itcbootcamp/`) лежат `1_Theory.md` («Урок 1: Введение в DevOps») и `2_Linux_1.md` («Урок 2. Работа с файлами и каталогами»), а также папки `Linux/`, `Docker/`, `Ansible/`, `Kubernetes/`, `Nginx/`, `Сеть/` и `Monitoring.pdf`. Судя по заголовкам, это первые уроки курса, которых нет в текущей директории (см. раздел 2). Их содержание в этом аудите **не анализировалось** и в карту тем не включено.

---

## 2. Фактическая структура курса

Порядок восстановлен по внутренней нумерации уроков, ссылкам «на следующем уроке» и «что вы уже умеете», а также по зависимостям тем. Уверенность указана для каждого шага.

```text
[0] Введение в DevOps (1_Theory.md — вне директории, не анализировался)
 │
[1] Linux ............ уроки 2*–16, 10.5        (2_Linux … 16_Linux)
[2] Networking ....... уроки 17–23               (17_Network … 23_Network)
[3] Ansible .......... уроки 24–31               (24_Ansible … 31_Ansible)
[4] Docker ........... уроки 1–8                 (1_Docker … 8_Docker, 32_Ansible = урок 3)
[5] Git & CI/CD ...... уроки 1, 1.1, 2–6
[6] Базы данных ...... уроки 1–2
[7] Monitoring ....... уроки 1–3
[8] Kubernetes ....... уроки 1–19 + Recap
 │
[?] 1_DevOps_additional — место в программе не определяется
 │
[→] Финальный проект (ещё не начат)
```

### Обоснование порядка

| Переход | Уверенность | Доказательства |
|---|---|---|
| Linux → Networking → Ansible | **Высокая** | Сквозная нумерация файлов 2…16 → 17…23 → 24…31. В `17_Network` и `18_Network` внутри написано «Урок 17» и «Урок 18». |
| Ansible → Docker | **Средняя** | Урок Docker №3 записан в файл `32_Ansible.md`, то есть он, вероятно, продолжил сквозную нумерацию после Ansible (31). Прямых ссылок между модулями нет. |
| Docker → Git/CI/CD, SQL, Monitoring | **Средняя** | SQL и Monitoring целиком построены на `docker run` и `docker compose`. В CI/CD есть Docker-стадия. |
| Порядок между Git/CI/CD, SQL и Monitoring | **Не определяется** | Перекрёстных ссылок нет. `1_k8s` (слайд 2 «Что уже умеете вы») перечисляет Linux, Docker, Docker Compose, Git + CI/CD, Сети, Мониторинг. SQL и Ansible там **не упомянуты**. |
| Всё → Kubernetes | **Высокая** | `1_k8s` прямо опирается на Docker, Compose, Git/CI/CD, сети и мониторинг. |

### Модуль 1. Linux (15 файлов)

| # урока (внутр.) | Файл | Тема |
|---|---|---|
| 1–2 | — | **Нет в директории.** Вероятно, это `../../1_Theory.md` и `../../2_Linux_1.md` (не анализировались). Мини-recap в `7_Linux` перечисляет темы блока «База Linux (1–4)»: FHS, навигация и help, файлы и каталоги. |
| 3 | `2_Linux.md` | Права доступа и владельцы |
| 4 | `4_Linux.md` | Пользователи, группы, sudo |
| 5 | `5_Linux.md` | Shell, потоки, ссылки, лимиты |
| 6 | `6_Linux.md` | Текстовые утилиты, редакторы, обзор сервера |
| 7 | `7_Linux.md` | Bash scripting + mini-recap уроков 1–6 |
| 8 | `8_Linux.md` | systemd |
| 9 | `9_Linux.md` | Процессы, сигналы, память, OOM |
| 10 | `10_Linux.md` | Блочные устройства, inode, mount, fstab, tmpfs |
| 10.5 | `10_5_Linux.md` | Разметка дисков (MBR/GPT) |
| 11 | `11_Linux.md` | LVM |
| 12 | `12_Linux.md` | Архивация, scp/rsync, пакетные менеджеры |
| 13 | `13_Linux.md` | cron + SSH (ключи, config, bastion) |
| 14 | `14_Linux.md` | Firewall (netfilter, iptables, ufw) |
| 15 | `15_Linux.md` | Nginx |
| 16 | `16_Linux.md` | Спецбиты, find, SFTP, namespaces, cgroups (финальный урок по Linux) |

### Модуль 2. Networking (7 файлов)

Внутренняя нумерация сбивается: 17, 18, затем «Урок 3»–«Урок 7». Похоже, сетевой модуль писался отдельным циклом (1–7) и позже встроен в сквозную нумерацию.

| Внутр. | Файл | Тема |
|---|---|---|
| 17 (≈1) | `17_Network.md` | OSI, TCP/IP, инкапсуляция, MTU |
| 18 (≈2) | `18_Network.md` | IPv4, CIDR, subnetting |
| 3 | `19_Network.md` | Порты, сокеты, состояния TCP |
| 4 | `20_Network.md` | DNS |
| 5 | `21_Network.md` | Маршрутизация |
| 6 | `22_Network.md` | NAT |
| 7 | `23_Network.md` | HTTP, HTTPS, TLS |

### Модуль 3. Ansible (8 файлов)

Фактический порядок по ссылкам «на следующем уроке»: **24 → 25 → 26 → 27 → 28 → 30 → 29 → 31**. `28_Ansible` («Урок 5») анонсирует handlers. `30_Ansible` помечен как «Урок 5.1» и посвящён handlers. `29_Ansible` (Roles) уже использует handlers, то есть идёт после 30.

| Файл | Тема |
|---|---|
| `24_Ansible.md` | Введение, IaC, архитектура, установка, SSH, первый inventory |
| `25_Ansible.md` | Inventory (static/dynamic, группы, переменные), ad-hoc, модули |
| `26_Ansible.md` | Playbooks, идемпотентность |
| `27_Ansible.md` | Facts, when, loop, block/rescue/always |
| `28_Ansible.md` | Variables, group_vars/host_vars, Jinja2 templates |
| `30_Ansible.md` | Handlers и notify (урок 5.1) |
| `29_Ansible.md` | Roles |
| `31_Ansible.md` | Recap + сквозная практика (роль nginx) |

### Модуль 4. Docker (8 файлов)

| Внутр. | Файл | Тема |
|---|---|---|
| 1 | `1_Docker.md` | Введение, контейнер vs VM, namespaces/cgroups (концептуально) |
| 2 | `2_Docker.md` | Базовые команды и жизненный цикл контейнера |
| **3** | **`32_Ansible.md`** | **Docker Image и Dockerfile** (имя файла ошибочное) |
| 4 | `4_Docker.md` | Dockerfile для приложения (Flask), .dockerignore |
| 5 | `5_Docker.md` | Volumes и bind mounts |
| 6 | `6_Docker.md` | Docker Network |
| 7 | `7_Docker.md` | Docker Compose |
| 8 | `8_Docker.md` | Debug, оптимизация, безопасность |

### Модуль 5. Git & CI/CD (7 файлов)

| Внутр. | Файл | Тема |
|---|---|---|
| 1 | `1_git_cicd.md` | Введение в Git (локальный репозиторий) |
| (1.1) | `1_1_git_cicd.md` | Remote, ветки, Merge Request, конфликты, .gitignore, отмена изменений, теги |
| 2 | `2_git_cicd.md` | Введение в CI/CD, установка GitLab, первый pipeline |
| 3 | `3_git_cicd.md` | Синтаксис `.gitlab-ci.yml` |
| 4 | `4_git_cicd.md` | rules, when, needs, artifacts |
| «4» | `5_git_cicd.md` | «Реальный» pipeline, cache, services, debug (внутри помечен «Урок 4») |
| — | `6_git_cicd.md` | Recap Git & CI/CD |

### Модуль 6. Базы данных (2 файла)

| Файл | Тема |
|---|---|
| `1_sql.md` | Основы БД для DevOps, PostgreSQL в Docker |
| `2_sql.md` | Stateful-приложения, volumes, backup/restore |

### Модуль 7. Monitoring (3 файла)

| Файл | Тема |
|---|---|
| `1_monitoring.md` | Основы мониторинга, Prometheus, Node Exporter, PromQL |
| `2_monitoring.md` | Grafana, дашборды, cAdvisor |
| `3_monitoring.md` | Alert rules, Alertmanager, Telegram |

### Модуль 8. Kubernetes (21 файл)

Начиная с `10_k8s` внутренний номер урока на 1 больше номера файла (10 → «Урок 11», …, 19 → «Урок 20»). Внутреннего «Урока 10» нет. Неясно, пропущен ли урок или сбита нумерация: `8_k8s` и `9_k8s` номера внутри не содержат. `20_k8s_recap` говорит о «20 уроках».

| Файл | Внутр. | Тема | Блок (по `20_k8s_recap`) |
|---|---|---|---|
| `1_k8s.md` | 1 | Введение, архитектура, установка k3s | Базовые объекты |
| `2_k8s.md` | 2 | Pod, lifecycle, init/multi-container, debug | Базовые объекты |
| `3_k8s.md` | 3 | Deployment, ReplicaSet, rollout/rollback | Базовые объекты |
| `4_k8s.md` | 4 | Services (ClusterIP/NodePort/LB), Endpoints, DNS | Базовые объекты |
| `5_k8s.md` | 5 | Namespace, Labels, Selectors | Базовые объекты |
| `6_k8s.md` | 6 | Networking model, DNS, troubleshooting | Эксплуатация |
| `7_k8s.md` | 7 | Ingress (Traefik в k3s) | Эксплуатация |
| `8_k8s.md` | — | ConfigMap и Secret | Эксплуатация |
| `9_k8s.md` | — | Volumes: emptyDir, hostPath | Эксплуатация |
| `10_k8s.md` | 11 | PV, PVC, StorageClass, PostgreSQL | Эксплуатация |
| `11_k8s.md` | 12 | StatefulSet, Headless Service | Production |
| `12_k8s.md` | 13 | DaemonSet, Job, CronJob | Production |
| `13_k8s.md` | 14 | Liveness / Readiness / Startup probes | Production |
| `14_k8s.md` / `14_k8s (2).md` | (15) | Requests, Limits, throttling, OOMKilled | Production |
| `15_k8s.md` | 16 | Helm | Production |
| `16_k8s.md` | 17 | HPA, Metrics Server | Production |
| `17_k8s.md` | (18) | Scheduling: taints, tolerations, affinity, topology spread, priority | Production |
| `18_k8s.md` | 19 | RBAC | Безопасность |
| `19_k8s.md` | 20 | NetworkPolicy, CNI | Безопасность |
| `20_k8s_recap.md` | — | Итог курса K8s + постановка финальной задачи | — |

### Вне модулей

`1_DevOps_additional.md` — сборник разнородных тем: стратегии деплоя, Redis, Nexus, логи, секреты, «Docker ≠ Production», debug mindset, практика *Command Line Murder Mystery* (терминальный квест). По смыслу это дополнительное занятие. По содержанию его нельзя однозначно привязать к месту в программе: квест рассчитан на навыки Linux, а Redis и стратегии деплоя — на уровень после Docker.

---

## 3. Список презентаций с реальными темами

Формат: **основная тема** · дополнительные темы · ключевые команды и артефакты · глубина и практика.

### Linux

| Файл | Основная тема | Дополнительные темы | Инструменты и примеры | Глубина / практика |
|---|---|---|---|---|
| `2_Linux.md` | Права доступа (r/w/x, владелец, группа) | Алгоритм проверки прав, вопросы с собеседований | `ls -l`, `chmod` (символьный и числовой), `chown`, `chgrp` | Базово / ✅ |
| `4_Linux.md` | Пользователи и группы | Типы пользователей, primary/secondary group, `/etc/passwd`, `/etc/shadow`, sudo vs root, sudoers | `useradd`, `usermod`, `groupadd`, `id`, `visudo` | Подробно / ✅ |
| `5_Linux.md` | Shell и потоки ввода-вывода | Bash как язык, redirection, pipe, hard link и symlink, лимиты | `ulimit`, `/etc/security/limits.conf`, `ln`, `ln -s` | Подробно / ✅ |
| `6_Linux.md` | Обработка текста | Редакторы (nano, vim, less), **Server Review** (память, диск, CPU, логи, пользователи, сеть, версии ПО) | `grep`, `sed`, `awk`, `cut`, `sort`, `uniq`, `free`, `df`, `top` | Подробно / ✅ |
| `7_Linux.md` | Bash scripting | Переменные, env, параметры, if/for/while, `while read`, exit codes, `set -e/-u`. Mini-recap уроков 1–6 (FHS, навигация, файлы, links, права, спецбиты, sudo, limits, потоки, редакторы) | Скрипты: проверка сервиса, анализ логов, массовые операции | Подробно / ✅ |
| `8_Linux.md` | systemd | init-системы, типы unit, секции `[Unit]/[Service]/[Install]`, `Type=`, Restart, env, override, targets, systemd vs cron | `systemctl`, `journalctl`, пример unit-файла | Подробно / ✅ |
| `9_Linux.md` | Процессы и сигналы | PID/PPID, дерево процессов, состояния, nice, RAM/swap, OOM Killer | `ps`, `top`, `htop`, `kill`, `nice`, `free`, `vmstat` | Подробно / ✅ |
| `10_Linux.md` | Блочные устройства и ФС | inode vs block, исчерпание inode, mount options, fstab и его ошибки, tmpfs | `df`, `du`, `mount`, `/etc/fstab` | Подробно / ✅ |
| `10_5_Linux.md` | Разметка дисков | MBR vs GPT, как Linux видит диски, связь с LVM | `lsblk`, `fdisk`, `parted`, `mkfs`, `mount` | Базово / ✅ |
| `11_Linux.md` | LVM | PV/VG/LV, online resize, кейс «диск закончился в проде» | `pvcreate`, `vgcreate`, `lvcreate`, `lvextend` | Подробно / ✅ |
| `12_Linux.md` | Архивация и передача файлов | Архив ≠ сжатие, бэкап логов, **пакетные менеджеры** (репозитории, зависимости, добавление репозитория) | `tar`, `gzip`, `zip`, `scp`, `rsync`, `apt`, `yum` | Подробно / ✅ |
| `13_Linux.md` | cron | **SSH**: асимметричное шифрование, ключи, отключение пароля, `~/.ssh/config`, bastion host | crontab, `ssh-keygen`, `ssh-copy-id`, `ProxyJump` | Подробно / ✅ |
| `14_Linux.md` | Firewall | Netfilter и цепочки, iptables vs nftables, stateful, default policy, логирование, инцидент-кейс | `ufw`, `iptables`, `ss` | Подробно / ✅ |
| `15_Linux.md` | Nginx | Архитектура, конфигурация, server block, location, reverse proxy, балансировка (upstream), диагностика | `nginx -t`, `sites-available`/`sites-enabled`, `curl` | Подробно / ✅ (слайды 16–18 отсутствуют) |
| `16_Linux.md` | Специальные биты (SUID, SGID, sticky) | `find` (+ `-exec`, очистка логов), SFTP, **namespaces** (`unshare`), **cgroups** (ограничение памяти) | `find`, `sftp`, `unshare`, cgroup fs | Базово / ✅ |

### Networking

| Файл | Основная тема | Дополнительные темы | Инструменты | Глубина / практика |
|---|---|---|---|---|
| `17_Network.md` | Модели OSI и TCP/IP | Путь запроса URL, TCP handshake, инкапсуляция, MTU, PMTUD | `ip`, `arp`, `traceroute`, `tcpdump`, `curl` | Подробно / ✅ |
| `18_Network.md` | IPv4 и subnetting | Маска, CIDR, network/broadcast, private/public, loopback, APIPA, деление /24 → /26, VLAN-логика, overlap CIDR | `ipcalc`, статический IP | Подробно / ✅ |
| `19_Network.md` | Порты и сокеты | LISTEN, 127.0.0.1 vs 0.0.0.0, состояния TCP, refused vs timeout, занятый порт | `ss`, `nc`/python TCP-сервер, firewall | Подробно / ✅ |
| `20_Network.md` | DNS | Recursive vs authoritative, A/AAAA/CNAME/MX, TTL, `/etc/hosts`, split-horizon | `dig` (+trace), `nslookup` | Подробно / ✅ |
| `21_Network.md` | Маршрутизация | Default gateway, таблица маршрутов, метрика, статические маршруты, TTL | `ip route`, `traceroute`, удаление и восстановление gateway | Подробно / ✅ |
| `22_Network.md` | NAT | SNAT, PAT, DNAT, NAT в production | `curl ifconfig.me` | Базово / ◐ (практика в основном на схемах; блоков кода нет) |
| `23_Network.md` | HTTP/HTTPS/TLS | Методы, статусы, headers, TLS handshake, сертификаты, CA, ошибки 502/503, Ingress, TLS termination | `curl -v`, `openssl s_client`, `openssl x509` | Базово / ✅ (команды без код-блоков) |

### Ansible

| Файл | Основная тема | Дополнительные темы | Примеры | Глубина / практика |
|---|---|---|---|---|
| `24_Ansible.md` | Введение в Ansible | IaC, CM-инструменты, agentless, архитектура (control/managed nodes), модули, playbook (обзор) | Лаборатория control + server1/2, SSH-ключи, первый inventory, `ansible -m ping` | Подробно / ✅ |
| `25_Ansible.md` | Inventory и ad-hoc | Static/dynamic inventory, группы, host/group vars, модули command, shell, apt, service, copy, file, `-b` | ad-hoc установка пакетов, управление сервисами, копирование | Подробно / ✅ |
| `26_Ansible.md` | Playbooks | Структура play, become, tasks, идемпотентность | Playbook nginx + service + copy, проверка идемпотентности | Подробно / ✅ |
| `27_Ansible.md` | Facts, условия, циклы | `gather_facts`, `setup`, `when`, `loop`, `block`/`rescue`/`always` | 6 практик | Подробно / ✅ |
| `28_Ansible.md` | Variables и Templates | vars, group_vars, host_vars, приоритет переменных, Jinja2, модуль template | Шаблон конфига nginx | Подробно / ✅ |
| `30_Ansible.md` | Handlers | notify, выполнение только при change, reload vs restart | Playbook с handler | Базово / ✅ |
| `29_Ansible.md` | Roles | Структура роли (tasks, handlers, templates, files, vars), `ansible-galaxy init` | Роль nginx | Подробно / ✅ |
| `31_Ansible.md` | Recap | Сквозная практика из 10 шагов (inventory → роль → template → handler → vars), типичные ошибки, best practices | ini, yaml, jinja2 | Подробно / ✅ |

### Docker

| Файл | Основная тема | Дополнительные темы | Примеры | Глубина / практика |
|---|---|---|---|---|
| `1_Docker.md` | Введение в контейнеризацию | «У меня работает», контейнер vs VM, image vs container, Docker Engine, Docker Hub, namespaces/cgroups (концепт) | Установка, `hello-world`, `run -it` | Базово / ✅ |
| `2_Docker.md` | Базовые команды Docker | Жизненный цикл, `-d`, `-p`, `ps`, `stop`/`start`/`rm`, images/rmi, logs, exec, inspect | nginx | Подробно / ✅ |
| `32_Ansible.md` | **Dockerfile и образы** | Слои, инструкции FROM/RUN/COPY/WORKDIR/CMD/ENTRYPOINT/EXPOSE, кэширование, плохой и хороший Dockerfile | Статический сайт на nginx | Подробно / ✅ |
| `4_Docker.md` | Контейнеризация приложения | Flask, requirements, WORKDIR, CMD vs ENTRYPOINT, override CMD, оптимизация, `.dockerignore`, отладка | Flask-приложение | Подробно / ✅ |
| `5_Docker.md` | Хранение данных | Эфемерность, bind mount vs named volume | nginx bind mount, PostgreSQL с volume | Подробно / ✅ |
| `6_Docker.md` | Docker Network | bridge, проблемы default bridge, пользовательские сети, встроенный DNS, публикация портов, `network inspect` | БД + приложение в одной сети | Подробно / ✅ |
| `7_Docker.md` | Docker Compose | services, ports, env, volumes, depends_on, команды, типичные ошибки (YAML, localhost, порядок запуска) | web + db, Flask + PostgreSQL | Подробно / ✅ |
| `8_Docker.md` | Debug, оптимизация, безопасность | logs, exec, inspect, stats, multi-stage build, `USER` (не root), секреты, не использовать `latest`, Trivy (упоминание), лимиты ресурсов, read-only (обзор) | Multi-stage, non-root | Подробно / ✅ |

### Git & CI/CD

| Файл | Основная тема | Дополнительные темы | Примеры | Глубина / практика |
|---|---|---|---|---|
| `1_git_cicd.md` | Основы Git | repository, commit, branch, три состояния файлов, правила commit-сообщений | `init`, `status`, `add`, `commit`, `log` | Базово / ✅ |
| `1_1_git_cicd.md` | Командная работа с Git | remote, GitLab, clone, origin, push/pull, ветки, MR, git workflow, конфликты, .gitignore, secrets, diff, log, show, restore, теги | Практика конфликта Developer A/B, speaker notes | Подробно / ✅ |
| `2_git_cicd.md` | Введение в CI/CD | CI vs Continuous Delivery vs Deployment, обзор инструментов (GitLab CI, Jenkins, GitHub Actions, CircleCI), runner | Установка GitLab self-hosted, первый `.gitlab-ci.yml` | Базово / ✅ |
| `3_git_cicd.md` | Синтаксис `.gitlab-ci.yml` | stages, job, script, image, variables, before_script, after_script | build/test/deploy (echo) | Подробно / ◐ |
| `4_git_cicd.md` | Управление pipeline | only/except, rules, when (manual), needs, artifacts | Pipeline с ограничениями | Подробно / ◐ |
| `5_git_cicd.md` | «Реальный» pipeline и debug | cache vs artifacts, services (postgres), retry, pipeline graph | npm install/test; стадии **docker и deploy — заглушки `echo`** | Базово / ◐ |
| `6_git_cicd.md` | Recap | Workflow, MR, runner, причины падений, секреты, merge vs rebase, revert vs reset, ускорение pipeline | Без кода | Поверхностно–базово / ✗ |

### Базы данных

| Файл | Основная тема | Дополнительные темы | Примеры | Глубина / практика |
|---|---|---|---|---|
| `1_sql.md` | Основы БД для DevOps | SQL vs NoSQL, архитектура, подключения, транзакции, индексы, репликация, backup, масштабирование, мониторинг БД (теория по 1 слайду) | PostgreSQL в Docker, `psql`, CREATE TABLE / INSERT / SELECT | Базово / ✅ |
| `2_sql.md` | БД в контейнерах: state и backup | stateless vs stateful, volumes (повтор Docker), виды backup, logical backup, хранение бэкапов, ошибки | `pg_dump`, `psql < backup.sql`, проверка restore | Базово / ✅ |

### Monitoring

| Файл | Основная тема | Дополнительные темы | Примеры | Глубина / практика |
|---|---|---|---|---|
| `1_monitoring.md` | Prometheus | Monitoring, logging, alerting, observability; что мониторить (инфра, приложение, бизнес); counter/gauge; time series; pull model; exporters; TSDB; labels; PromQL; `rate()` | Node Exporter + Prometheus в docker compose, `prometheus.yml` | Подробно / ✅ |
| `2_monitoring.md` | Grafana | datasource, dashboard, panel, типы визуализаций, хороший и плохой dashboard, thresholds, variables, импорт community dashboards, cAdvisor | Node Exporter Full, метрики контейнеров | Подробно / ✅ |
| `3_monitoring.md` | Alerting | Хороший и плохой alert, alert fatigue, thresholds, lifecycle (inactive/pending/firing), `for`, alert rules, Alertmanager routing, warning vs critical | Alertmanager → Telegram, нагрузка через `stress`/`yes` | Подробно / ✅ |

### Kubernetes

| Файл | Основная тема | Дополнительные темы | Примеры | Глубина / практика |
|---|---|---|---|---|
| `1_k8s.md` | Введение в Kubernetes | Оркестрация, Control Plane, Node, Pod, Scheduler, kubelet, desired state, self-healing | Установка **k3s** (master + worker), первый deployment | Подробно / ✅ |
| `2_k8s.md` | Pod | Container vs Pod, shared network/storage, multi-container, init container, lifecycle, CrashLoopBackOff | logs, describe, exec, events, сломанные Pod | Подробно / ✅ |
| `3_k8s.md` | Deployment и ReplicaSet | Reconciliation loop, controller manager, scaling, rolling update, rollout history, rollback, debugging | `kubectl rollout`, сценарии поломок | Подробно / ✅ |
| `4_k8s.md` | Services | Endpoints, labels/selector, service discovery, DNS, ClusterIP, NodePort, LoadBalancer (Pending в k3s), debug pod | frontend/backend demo, broken selector | Подробно / ✅ |
| `5_k8s.md` | Namespace, Labels, Selectors | Namespace ≠ security, matchLabels, labels в monitoring и GitOps (упоминание), best practices | Поломка labels специально | Подробно / ✅ |
| `6_k8s.md` | Сетевая модель K8s | Pod IP, localhost в Pod, cross-node, overlay (интуитивно), DNS FQDN, troubleshooting (selector, targetPort, namespace, app not listening) | debug pod, nslookup, curl | Подробно / ✅ |
| `7_k8s.md` | Ingress | Reverse proxy, Ingress Controller (**Traefik**), host-based и path-based routing, L7, troubleshooting | `/etc/hosts`, curl, логи Traefik | Подробно / ✅ |
| `8_k8s.md` | ConfigMap и Secret | env, envFrom, монтирование как файлов, base64 ≠ шифрование, data/stringData, rollout restart; Vault, ESO, Sealed Secrets (обзор) | Deployment + ConfigMap + Secret, демо ошибок | Подробно / ✅ |
| `9_k8s.md` | Volumes | Эфемерность, stateless vs stateful, emptyDir (shared между контейнерами), hostPath и его риски, permissions | multi-container Pod с emptyDir, hostPath (**на Minikube**) | Подробно / ✅ |
| `10_k8s.md` | PV/PVC | StorageClass, dynamic provisioning, local-path (k3s), access modes, reclaim policy, PVC Pending | PostgreSQL + PVC с проверкой persistence | Подробно / ✅ (3 слайда — только картинки, которых нет) |
| `11_k8s.md` | StatefulSet | Stable identity, headless service, DNS Pod-ов, ordered startup/shutdown, volumeClaimTemplates, scaling | StatefulSet PostgreSQL | Подробно / ✅ |
| `12_k8s.md` | DaemonSet, Job, CronJob | Выбор workload, backoffLimit, cron-синтаксис, cleanup, Promtail и Node Exporter как DaemonSet | Ночной backup через CronJob | Подробно / ✅ (5 слайдов — только картинки, которых нет) |
| `13_k8s.md` | Probes | Running ≠ Healthy, liveness, readiness, startup, HTTP/TCP/exec, тайминги, failureThreshold | Сломанная liveness, endpoints при readiness | Подробно / ✅ |
| `14_k8s.md` | Requests и Limits | Scheduler учитывает requests, единицы CPU и памяти (MB vs MiB), CPU throttling, OOMKilled, связь с HPA | Deployment с requests, throttling | Подробно / ✅ |
| `14_k8s (2).md` | То же, что `14_k8s.md` | Те же 30 слайдов; Quarto/reveal.js, mermaid вместо PNG | — | Дубликат |
| `15_k8s.md` | Helm | Chart vs release, репозитории (Bitnami), values.yaml, templates, helpers, render, upgrade, history, rollback, `--set`, values по окружениям | Свой chart, nginx из репозитория | Подробно / ✅ |
| `16_k8s.md` | HPA | Виды autoscaling, Metrics Server vs Prometheus, зависимость от requests, scale up/down, memory и несколько метрик, HPA ≠ CA ≠ VPA | Нагрузка циклическим curl | Подробно / ✅ |
| `17_k8s.md` | Scheduling | Filter/Score, nodeSelector, node affinity (required/preferred), taints/tolerations, NoExecute, pod (anti-)affinity, topology spread, priority/preemption, паттерны infra- и GPU-нод | Pod в Pending, лабораторная | Подробно / ✅ |
| `18_k8s.md` | RBAC | ServiceAccount, Role/ClusterRole, (Cluster)RoleBinding, verbs, least privilege, `auth can-i`, Forbidden, примеры для monitoring и GitOps | Namespace + SA + Role + Binding | Подробно / ✅ |
| `19_k8s.md` | NetworkPolicy | Zero Trust, CNI (Flannel, Calico, Cilium), ingress/egress, default deny, namespaceSelector, блокировка DNS при egress | deny-all → allow frontend→backend | Подробно / ✅ |
| `20_k8s_recap.md` | Итог курса Kubernetes | Сводка всех объектов, путь запроса Browser → Ingress → Service → Pod → DB, постановка финальной задачи (frontend + backend + postgres) | — | Обзор / ◐ |

### Разное

| Файл | Основная тема | Дополнительные темы | Глубина / практика |
|---|---|---|---|
| `1_DevOps_additional.md` | Подборка DevOps-практик | Стратегии деплоя (recreate, rolling, blue/green, canary), Redis (`SET`/`GET`), artifact repository (Nexus), уровни логирования, хранение секретов, «Docker ≠ Production», debug mindset; практика — *Command Line Murder Mystery* (cat/grep/less/find) | Поверхностно (по 3–6 слайдов на тему) / ◐ |

---

## 4. Карта изученных концепций по направлениям

Указана только та глубина, которая подтверждается содержимым. Упоминания вынесены отдельно в конце каждого направления.

### 4.1 Linux и администрирование

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| FHS, навигация, работа с файлами | `7_Linux` (mini-recap); основной урок вне директории | Поверхностно (в этой директории) | ✗ |
| Права доступа rwx, chmod/chown | `2_Linux`, recap в `7_Linux` | Базово | ✅ |
| SUID / SGID / sticky bit | `16_Linux`, `7_Linux` | Базово | ✅ |
| Пользователи, группы, sudo/sudoers | `4_Linux` | Подробно | ✅ |
| Shell, stdin/stdout/stderr, redirection, pipe | `5_Linux` | Подробно | ✅ |
| Hard link и symlink | `5_Linux` | Базово | ✅ |
| Лимиты (ulimit, limits.conf) | `5_Linux` | Базово | ✅ |
| Текстовые утилиты (grep, sed, awk, cut, sort, uniq) | `6_Linux` | Подробно | ✅ |
| Редакторы (nano, vim, less) | `6_Linux` | Базово | ✗ |
| Server review (чек-лист обзора сервера) | `6_Linux` | Базово | ✅ |
| Bash scripting (переменные, условия, циклы, exit codes, `set -eu`) | `7_Linux` | Подробно | ✅ |
| systemd: units, services, journalctl, override, targets | `8_Linux` | Подробно | ✅ |
| Процессы, сигналы, nice | `9_Linux` | Подробно | ✅ |
| Память, swap, OOM Killer | `9_Linux` | Базово | ✅ |
| Блочные устройства, inode, df/du | `10_Linux` | Подробно | ✅ |
| mount, fstab, tmpfs | `10_Linux` | Подробно | ✅ |
| Разметка дисков (MBR/GPT, fdisk/parted, mkfs) | `10_5_Linux` | Базово | ✅ |
| LVM (PV/VG/LV, resize) | `11_Linux` | Подробно | ✅ |
| Архивация (tar, gzip, zip) | `12_Linux` | Базово | ✅ |
| Передача файлов (scp, rsync, SFTP) | `12_Linux`, `16_Linux` | Базово | ✅ |
| Пакетные менеджеры (apt, yum, репозитории) | `12_Linux` | Базово | ✅ |
| cron | `13_Linux` (+ сравнение в `8_Linux`) | Подробно | ✅ |
| SSH: ключи, config, отключение пароля, bastion | `13_Linux` | Подробно | ✅ |
| Firewall: netfilter, iptables, ufw, nftables (сравнение) | `14_Linux` | Подробно | ✅ |
| Nginx: server block, location, reverse proxy, load balancing | `15_Linux` | Подробно | ✅ |
| find (+ exec) | `16_Linux` | Базово | ✅ |
| namespaces, cgroups | `16_Linux`, `1_Docker` | Базово | ✅ |

*Только упоминания:* yum (минимально), htop.

### 4.2 Компьютерные сети

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| OSI / TCP/IP, инкапсуляция | `17_Network` | Подробно | ✅ |
| TCP handshake, состояния TCP | `17_Network`, `19_Network` | Подробно | ✅ |
| MTU, PMTUD | `17_Network` | Базово | ✗ |
| ARP, интерфейсы, traceroute | `17_Network`, `21_Network` | Базово | ✅ |
| tcpdump | `17_Network` | Базово | ✅ |
| IPv4, CIDR, subnetting, private/public | `18_Network` | Подробно | ✅ |
| Статический IP | `18_Network` | Базово | ✅ |
| Порты, сокеты, LISTEN, 127.0.0.1 vs 0.0.0.0 | `19_Network` (+ `6_k8s`, `7_Docker`) | Подробно | ✅ |
| Connection refused vs timeout | `19_Network` | Подробно | ✅ |
| DNS: resolver, authoritative, записи, TTL, /etc/hosts, split-horizon | `20_Network` | Подробно | ✅ |
| Маршрутизация: gateway, таблица маршрутов, статические маршруты | `21_Network` | Подробно | ✅ |
| NAT: SNAT, PAT, DNAT | `22_Network` | Базово | ◐ |
| HTTP: методы, статусы, headers | `23_Network` | Базово | ✅ |
| TLS, сертификаты, CA, openssl | `23_Network` | Базово | ✅ |
| Ошибки 502/503, TLS termination | `23_Network` | Поверхностно–базово | ✗ |

*Только упоминания:* VLAN (логическое деление), Let's Encrypt/certbot, IPv6 (только запись AAAA).

### 4.3 Автоматизация и скриптинг

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| Bash scripting | `7_Linux` | Подробно | ✅ |
| cron / systemd как средства автоматизации | `13_Linux`, `8_Linux` | Подробно | ✅ |
| IaC и Configuration Management (концепция) | `24_Ansible` | Базово | ✗ |
| Ansible: архитектура, inventory (static), ad-hoc | `24_Ansible`, `25_Ansible` | Подробно | ✅ |
| Dynamic inventory | `25_Ansible` | Поверхностно | ✗ |
| Playbooks, модули, идемпотентность | `26_Ansible` | Подробно | ✅ |
| Facts, when, loop, block/rescue/always | `27_Ansible` | Подробно | ✅ |
| Variables, group_vars/host_vars, приоритет | `28_Ansible` | Подробно | ✅ |
| Jinja2 templates | `28_Ansible`, `31_Ansible` | Базово | ✅ |
| Handlers / notify | `30_Ansible`, `29_Ansible` | Базово | ✅ |
| Roles | `29_Ansible`, `31_Ansible` | Подробно | ✅ |

*Только упоминания:* Puppet, Chef, SaltStack (сравнение CM), Python (контекст), Terraform (в списке файлов, которые хранятся в Git).

### 4.4 Docker и контейнеризация

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| Контейнер vs VM, image vs container | `1_Docker`, `32_Ansible` | Базово | ✅ |
| CLI: run, ps, logs, exec, inspect, rm, rmi | `2_Docker`, `8_Docker` | Подробно | ✅ |
| Dockerfile: инструкции, слои, кэш | `32_Ansible`, `4_Docker` | Подробно | ✅ |
| CMD vs ENTRYPOINT | `32_Ansible`, `4_Docker` | Базово | ✅ |
| .dockerignore | `4_Docker`, `8_Docker` | Базово | ✅ |
| Multi-stage build | `8_Docker` | Базово | ✅ |
| Volumes и bind mounts | `5_Docker`, `2_sql` | Подробно | ✅ |
| Docker networks, встроенный DNS | `6_Docker` | Подробно | ✅ |
| Docker Compose | `7_Docker`, а также `1_monitoring`, `2_monitoring`, `3_monitoring` | Подробно | ✅ |
| Безопасность: non-root, секреты, теги вместо latest | `8_Docker` | Базово | ✅ |
| Ограничения ресурсов, docker stats | `8_Docker` | Базово | ✅ |

*Только упоминания:* Trivy (сканирование образов), read-only filesystem, Docker Hub и registry (без `docker push` и приватного registry).

### 4.5 Git и CI/CD

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| Git: init, add, commit, status, log | `1_git_cicd` | Базово | ✅ |
| Remote, clone, push/pull, origin | `1_1_git_cicd` | Подробно | ✅ |
| Ветки, Merge Request, git workflow | `1_1_git_cicd`, `6_git_cicd` | Подробно | ✅ |
| Merge-конфликты | `1_1_git_cicd` | Базово | ✅ |
| .gitignore, секреты в Git | `1_1_git_cicd` | Базово | ✅ |
| diff, show, restore, отмена изменений, теги | `1_1_git_cicd` | Базово | ✅ |
| Merge vs rebase, revert vs reset | `6_git_cicd` | Поверхностно | ✗ |
| Понятия CI, Continuous Delivery, Continuous Deployment | `2_git_cicd`, `6_git_cicd` | Базово | ✗ |
| Установка GitLab, runner (концепт) | `2_git_cicd` | Базово | ✅ |
| `.gitlab-ci.yml`: stages, jobs, script, image, variables, before/after_script | `3_git_cicd` | Подробно | ◐ (job-и на echo) |
| rules, when: manual, needs | `4_git_cicd` | Подробно | ◐ |
| artifacts vs cache | `4_git_cicd`, `5_git_cicd`, `6_git_cicd` | Базово | ◐ |
| services в CI | `5_git_cicd` | Поверхностно | ◐ |
| Debug pipeline | `5_git_cicd`, `6_git_cicd` | Базово | ◐ |
| Сборка Docker-образа и deploy из pipeline | `5_git_cicd` | **Поверхностно** (только echo-заглушки) | ◐ |

*Только упоминания:* Jenkins, GitHub Actions, CircleCI (обзор), CI/CD variables и хранение секретов, push в registry.

### 4.6 Базы данных

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| Типы БД, SQL vs NoSQL | `1_sql` | Поверхностно | ✗ |
| Транзакции, индексы, репликация, масштабирование | `1_sql` | Поверхностно (по 1 слайду) | ✗ |
| PostgreSQL в Docker, psql | `1_sql`, `2_sql`, `5_Docker`, `7_Docker` | Базово | ✅ |
| SQL: CREATE TABLE, INSERT, SELECT | `1_sql`, `10_k8s` | Поверхностно | ✅ |
| Stateful vs stateless | `2_sql`, `9_k8s`, `11_k8s` | Подробно (суммарно) | ✅ |
| Backup и restore (pg_dump/psql) | `2_sql` | Базово | ✅ |
| PostgreSQL в Kubernetes (PVC, StatefulSet) | `10_k8s`, `11_k8s` | Базово | ✅ |

*Только упоминания:* MySQL, MongoDB, Redis (`1_DevOps_additional`, `SET`/`GET`), мониторинг БД.

### 4.7 Мониторинг и observability

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| Monitoring / logging / alerting / observability (определения) | `1_monitoring` | Базово | ✗ |
| Типы метрик, time series, labels | `1_monitoring` | Базово | ✗ |
| Prometheus: pull model, targets, scrape, TSDB | `1_monitoring` | Подробно | ✅ |
| Node Exporter, cAdvisor | `1_monitoring`, `2_monitoring` | Базово | ✅ |
| PromQL, rate() | `1_monitoring`, `2_monitoring`, `3_monitoring` | Базово | ✅ |
| Grafana: datasource, dashboards, panels, variables, импорт | `2_monitoring` | Подробно | ✅ |
| Alert rules, Alertmanager, routing, Telegram | `3_monitoring` | Подробно | ✅ |
| Принципы хорошего алерта, alert fatigue | `3_monitoring` | Базово | ✗ |
| Metrics Server (K8s) | `16_k8s` | Базово | ✅ |
| Логи: уровни логирования, работа с логами | `1_DevOps_additional`, `8_Linux` (journalctl), `2_Docker`/`8_Docker` (docker logs) | Поверхностно–базово | ◐ |

*Только упоминания:* Loki, Promtail (как пример DaemonSet), ELK, мониторинг в Kubernetes (Prometheus/Grafana как Helm-чарты).

### 4.8 Kubernetes

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| Архитектура (control plane, kubelet, scheduler, controller manager) | `1_k8s`, `3_k8s`, `20_k8s_recap` | Подробно | ✅ |
| Установка кластера k3s | `1_k8s` | Базово | ✅ |
| Desired state, reconciliation, self-healing | `1_k8s`, `3_k8s` | Подробно | ✅ |
| Pod, multi-container, init container, lifecycle | `2_k8s` | Подробно | ✅ |
| Deployment, ReplicaSet, scaling, rolling update, rollback | `3_k8s` | Подробно | ✅ |
| Service (ClusterIP, NodePort, LoadBalancer), Endpoints | `4_k8s`, `6_k8s` | Подробно | ✅ |
| DNS в кластере, service discovery | `4_k8s`, `6_k8s`, `11_k8s` | Подробно | ✅ |
| Namespace, labels, selectors | `5_k8s` | Подробно | ✅ |
| Сетевая модель, overlay (интуитивно) | `6_k8s` | Базово | ✅ |
| Ingress (Traefik), host- и path-based routing | `7_k8s` | Подробно | ✅ |
| ConfigMap, Secret | `8_k8s` | Подробно | ✅ |
| emptyDir, hostPath | `9_k8s` | Подробно | ✅ |
| PV, PVC, StorageClass, access modes, reclaim policy | `10_k8s` | Подробно | ✅ |
| StatefulSet, headless service | `11_k8s` | Подробно | ✅ |
| DaemonSet, Job, CronJob | `12_k8s` | Подробно | ✅ |
| Liveness, readiness, startup probes | `13_k8s` | Подробно | ✅ |
| Requests, limits, throttling, OOMKilled | `14_k8s` | Подробно | ✅ |
| Helm (использование и создание chart) | `15_k8s` | Подробно | ✅ |
| HPA, Metrics Server | `16_k8s`, `14_k8s` | Подробно | ✅ |
| Scheduling: taints, affinity, topology spread, priority | `17_k8s` | Подробно | ✅ |
| RBAC, ServiceAccount | `18_k8s` | Подробно | ✅ |
| NetworkPolicy, CNI | `19_k8s` | Подробно | ✅ |
| Debugging workflow (describe, logs, events, debug pod) | `2_k8s`, `3_k8s`, `4_k8s`, `6_k8s`, `7_k8s` и др. | Подробно | ✅ |

*Только упоминания:* Cluster Autoscaler, VPA, Vault, External Secrets Operator, Sealed Secrets, GitOps/ArgoCD, cert-manager, Calico/Cilium (примеры установки без полноценной лабораторной), GPU-ноды, managed K8s в облаках.

### 4.9 Общие DevOps-практики

| Концепция | Файлы | Глубина | Практика |
|---|---|---|---|
| Стратегии деплоя (recreate, rolling, blue/green, canary) | `1_DevOps_additional`; rolling — подробно в `3_k8s` | Поверхностно (кроме rolling) | ✗ |
| Artifact repository (Nexus) | `1_DevOps_additional` | Поверхностно | ✗ |
| Управление секретами (принципы) | `1_DevOps_additional`, `1_1_git_cicd`, `6_git_cicd`, `8_Docker`, `8_k8s` | Базово (суммарно) | ◐ |
| Debug / troubleshooting mindset | Почти все модули | Подробно (сквозная тема) | ✅ |

---

## 5. Дублирующиеся и пересекающиеся темы

### 5.1 Прямые дубликаты

| Файлы | Характер | Отличия |
|---|---|---|
| `14_k8s.md` ↔ `14_k8s (2).md` | Один и тот же урок (30 слайдов, совпадающие заголовки) | `14_k8s.md` сделан в Marp и ссылается на 8 PNG, которых нет. `14_k8s (2).md` сделан в Quarto/reveal.js, вместо картинок — mermaid-диаграммы. В начале `(2)` стоит посторонняя диаграмма Pod → PVC → PV → Storage, по-видимому из урока про storage. **Нужно выбрать один вариант.** |

### 5.2 Ошибочно названные файлы

| Файл | Фактическое содержание |
|---|---|
| `32_Ansible.md` | «Урок 3. Docker Image и Dockerfile» — недостающий `3_Docker` |
| `2_Linux.md` | Внутри «Урок 3. Права доступа» (номер файла не совпадает с номером урока) |
| `5_git_cicd.md` | Внутри «Урок 4», хотя `4_git_cicd` тоже фактически урок 4 |
| `19–23_Network.md` | Внутри «Урок 3…7» (локальная нумерация модуля) |
| `10–19_k8s.md` | Внутренний номер = номер файла + 1 |
| `29_Ansible.md` / `30_Ansible.md` | По логике порядок обратный: handlers (30, «5.1») идут перед roles (29) |

### 5.3 Пересечения (одна тема с разных сторон)

| Тема | Где | Характер пересечения |
|---|---|---|
| Namespaces и cgroups | `1_Docker` (концепт) → `16_Linux` (демо через unshare и cgroup fs) → `14_k8s` (limits) | Последовательное углубление. В `16_Linux` есть явная связь с контейнерами. |
| Хранение данных в контейнерах | `5_Docker` → `2_sql` (слайды 8–17 почти повторяют `5_Docker`) → `9_k8s` → `10_k8s` → `11_k8s` | `2_sql` дублирует Docker volumes. В K8s тема stateless/stateful объясняется заново в трёх уроках подряд. |
| PostgreSQL как учебная нагрузка | `5_Docker`, `6_Docker`, `7_Docker`, `1_sql`, `2_sql`, `10_k8s`, `11_k8s` | Сквозной пример: удачно для преемственности, но базовые шаги (запуск и psql) повторяются. |
| Dockerfile | `32_Ansible` (инструкции, слои, кэш) → `4_Docker` (WORKDIR, CMD vs ENTRYPOINT, оптимизация, .dockerignore) → `8_Docker` (оптимизация, multi-stage, .dockerignore) | CMD vs ENTRYPOINT в двух уроках, порядок слоёв и кэш — в трёх, .dockerignore — в двух. |
| Service discovery и DNS | `20_Network` (DNS) → `6_Docker` (DNS в user-defined network) → `4_k8s` → `6_k8s` → `11_k8s` (DNS StatefulSet) → `19_k8s` (DNS при egress) | **`4_k8s` и `6_k8s` пересекаются сильнее всего**: оба разбирают Service, Endpoints, DNS, debug pod, selector mismatch и troubleshooting workflow. `5_k8s` в третий раз ломает selector. |
| localhost / 0.0.0.0 / bind | `19_Network`, `7_Docker` (ошибка localhost), `6_k8s` (localhost в Pod) | Полезный повтор в трёх контекстах |
| Reverse proxy и балансировка | `15_Linux` (Nginx) → `7_k8s` (Ingress как reverse proxy) → `23_Network` (502/503, Ingress, TLS termination) | `23_Network` ссылается на Ingress, хотя по порядку курса K8s идёт позже. |
| Периодические задачи | `13_Linux` (cron), `8_Linux` (systemd vs cron), `12_k8s` (CronJob) | Cron-синтаксис объясняется дважды. |
| SSH-ключи | `13_Linux` → `24_Ansible` | Повторная генерация и копирование ключа (оправдано как подготовка лаборатории). |
| Firewall и сетевая недоступность | `14_Linux`, `19_Network` (timeout через firewall), `19_k8s` (NetworkPolicy) | Последовательное развитие темы |
| Ресурсы, OOM, autoscaling | `9_Linux` (OOM Killer) → `8_Docker` (лимиты) → `14_k8s` (+ слайды 27–28 про HPA) → `16_k8s` (HPA) | Расчёт HPA есть и в `14_k8s`, и в `16_k8s`. |
| Rolling update и стратегии деплоя | `1_DevOps_additional` (4 стратегии) ↔ `3_k8s` (rolling update, rollback) | Пересечение по rolling update |
| Секреты | `1_1_git_cicd`, `6_git_cicd`, `1_DevOps_additional`, `8_Docker`, `8_k8s` | Принцип «не хранить секреты в коде» повторяется 5 раз; практика есть только в `8_k8s`. |
| Handlers в Ansible | `29_Ansible` (раздел «Практика 3 — handlers») ↔ `30_Ansible` (целый урок) ↔ `31_Ansible` | Тема в двух уроках подряд |
| Labels | `1_monitoring` (Prometheus labels) ↔ `5_k8s` (K8s labels, связь с monitoring) | Одно понятие в разных системах; связь проведена в `5_k8s`. |
| Monitoring-агенты | `1_monitoring`, `2_monitoring` (Node Exporter, cAdvisor) ↔ `12_k8s` (Node Exporter и Promtail как DaemonSet) ↔ `16_k8s` (Metrics Server vs Prometheus) | Связка проведена |
| Логи | `8_Linux` (journalctl), `2_Docker`/`8_Docker` (docker logs), `1_DevOps_additional` (уровни логирования), `2_k8s` (kubectl logs), `1_monitoring` (определение logging) | Тема разбросана; отдельного урока по логированию нет. |
| Recap-уроки | `7_Linux` (mini-recap), `6_git_cicd`, `31_Ansible`, `20_k8s_recap` | В модулях Docker, Network, SQL и Monitoring recap-урока нет. |

---

## 6. Предварительные замечания о качестве и полноте

### 6.1 Сильные стороны

1. **Единый методический шаблон** почти во всех уроках: «зачем это DevOps-у» → теория с аналогиями → практика → типичные ошибки → самопроверка или квиз → домашнее задание.
2. **Сквозной troubleshooting-подход.** Почти каждый урок содержит намеренно сломанные сценарии (broken pod, selector mismatch, wrong targetPort, broken fstab, Forbidden, PVC Pending, alert firing instantly). Для junior-уровня это очень ценно.
3. **Kubernetes-модуль — самый проработанный:** 20 уроков, ≈ 42 % объёма, практика с YAML в каждом уроке, есть даже продвинутые темы (scheduling, NetworkPolicy, RBAC).
4. **Linux и Networking хорошо покрывают эксплуатационную базу:** systemd, процессы и OOM, диски/LVM/fstab, firewall, порты и сокеты, DNS, маршрутизация.
5. **Есть связки между модулями:** namespaces/cgroups (Linux ↔ Docker), labels (Prometheus ↔ K8s), DaemonSet ↔ Node Exporter, localhost (Network ↔ Docker ↔ K8s).

### 6.2 Структурные проблемы

| # | Проблема | Где |
|---|---|---|
| 1 | Имена файлов не отражают содержание или порядок | `32_Ansible` = Docker 3; порядок `29`/`30` в Ansible; `2_Linux` = урок 3 |
| 2 | Три несовместимые схемы нумерации: сквозная (Linux → Network → Ansible), локальная в модуле (Docker, Git, SQL, Monitoring, K8s) и смешанная (Network 17, 18, затем 3–7) | Вся директория |
| 3 | Смещение внутренних номеров в K8s (+1 с `10_k8s`); «Урок 10» отсутствует или пропущен | `10_k8s` … `19_k8s` |
| 4 | Дубликат урока в двух форматах | `14_k8s.md`, `14_k8s (2).md` |
| 5 | Нет уроков Linux 1–2 в директории (вероятно, `../../1_Theory.md` и `../../2_Linux_1.md`) | — |
| 6 | Место `1_DevOps_additional` в программе неясно; сам урок — смесь несвязанных тем | `1_DevOps_additional.md` |
| 7 | Модули неравномерны по объёму: K8s — 20 уроков, SQL — 2 урока (667 строк) | — |

### 6.3 Технические дефекты материалов

| # | Дефект | Где |
|---|---|---|
| 1 | **35 ссылок на локальные изображения, а самих файлов в директории нет.** Слайды, состоящие только из картинки, при показе пустые: `10_k8s` (слайды 10, 14, 37) и `12_k8s` (11, 12, 22, 27, 48). Ещё картинки внутри слайдов: `10_k8s` (1), `12_k8s` (2), `13_k8s` (7), `14_k8s` (8), `17_k8s` (4), `16_k8s` (1), `18_k8s` (1), `1_Docker` (2), `1_git_cicd` (1) | K8s, Docker, Git |
| 2 | Внешние картинки подгружаются с чужих сайтов (miro.medium.com, pikabu.ru, liquidweb.com) — при недоступности хоста слайд ломается | `11_Linux`, `1_k8s`, `24_Ansible` |
| 3 | Пропущены слайды 16–18 (нумерация 15 → 19) | `15_Linux` |
| 4 | Команды записаны обычным текстом без код-блоков; в командах авто-ссылки вида `curl -v [https://example.com](https://example.com)` — при копировании команда не работает | `23_Network`, `2_git_cicd`, частично `22_Network` |
| 5 | Лишняя закрывающая ```` ``` ```` в конце файла | `22_Network`, `25_Ansible` |
| 6 | Разная среда для K8s: везде k3s, но в `9_k8s` практика hostPath описана для **Minikube** | `9_k8s` |
| 7 | Разный стиль: эмодзи-заголовки в `2_git_cicd`, `5_git_cicd`, `1_sql`; «Слайд N» есть только в части файлов; заголовок `1_k8s` в кавычках «“Kubernetes”» | — |
| 8 | Анонсы не совпадают с фактом: `26_Ansible` анонсирует variables/templates, а следующий урок (`27`) — про conditions/loops | `26_Ansible` |

### 6.4 Наблюдения о полноте (без предложений по расширению)

Ниже — факты о том, что в материалах **недостаточно раскрыто**. Это важно для оценки готовности к финальному проекту.

1. **CI/CD не доходит до реальной доставки.** В практиках стадии `docker` и `deploy` — это `echo "docker build"` и `echo "deploy"`. В материалах нет сборки образа в pipeline, `docker push` в registry, деплоя на сервер или в Kubernetes, а также работы с CI/CD variables для секретов.
2. **Связка CI/CD ↔ Kubernetes не проведена ни в одном уроке.** GitOps/ArgoCD только упоминаются.
3. **SQL представлен минимально:** 3 типа запросов (CREATE, INSERT, SELECT). Пользователей и прав БД, миграций, UPDATE/DELETE/JOIN в материалах нет. Транзакции, индексы и репликация — по одному теоретическому слайду.
4. **Логирование как отдельная практика отсутствует.** Есть определения и `logs`-команды отдельных инструментов. Loki, Promtail и ELK только упоминаются.
5. **Мониторинг Kubernetes-кластера** (Prometheus/Grafana внутри K8s) не практикуется: есть только Metrics Server для HPA и упоминания Helm-чартов.
6. **TLS в Kubernetes:** TLS termination и cert-manager только упоминаются. Ingress разбирается на HTTP.
7. **Ansible:** нет управления секретами (Ansible Vault не встречается). Dynamic inventory — на уровне определения.
8. **Docker registry:** приватный registry, тегирование и публикация образов не практикуются.
9. **Финальная задача** в `20_k8s_recap` сформулирована как список объектов (Deployment, Service, Ingress, ConfigMap, Secret, PVC, Probes, Requests/Limits, RBAC, NetworkPolicy) без критериев приёмки. Её связь с Git/CI/CD, Monitoring и Ansible не обозначена.
10. **Неоднозначности, которые этот аудит не может снять без автора курса:**
    - был ли K8s-урок «10» (и о чём он);
    - фактический порядок модулей Git/CI/CD, SQL и Monitoring;
    - место `1_DevOps_additional` и какой из двух вариантов урока 14 актуален;
    - входят ли материалы из `../../` (`1_Theory.md`, `2_Linux_1.md`, папки `Linux/`, `Docker/`, `Nginx/`, `Сеть/` и т. д.) в текущую программу 2026 года.
