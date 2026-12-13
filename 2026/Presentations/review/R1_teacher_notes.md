# Повторение 1. Linux — заметки преподавателя

Слайды: `R1_Linux_review.md` · Скрипты: `lab1/break.sh`, `lab1/check.sh`, `lab1/reset.sh`

## Перед уроком (10 минут)

1. Скопировать `lab1/` на каждую учебную ВМ (Ubuntu/Debian), например так:
   `scp -r lab1 user@vm:~/`
2. На ВМ: `sudo bash ~/lab1/break.sh`. Скрипт работает около 10 секунд.
3. Сразу проверить: `sudo bash ~/lab1/check.sh` — должны быть почти одни ❌.
4. Если что-то пошло не так: `sudo bash ~/lab1/reset.sh`, затем снова `break.sh`.

Скрипт **не трогает корневой диск**: «забитые» разделы — это loop-образы на 300 МБ и 64 МБ в `/srv/images`. В fstab они добавлены с `nofail`, так что перезагрузка ВМ безопасна.

Нужны: `python3`, `cron`, `curl` (обычно уже есть). Ключ для тикета 5 студенты генерируют сами (`ssh-keygen`).

## Тайминг

| Время | Блок | Подсказка |
|---|---|---|
| 0:00–0:10 | Входной квиз | Ответы собрать письменно; разбирать коротко, только самые частые ошибки |
| 0:10–0:35 | Карта модуля | Сначала студенты выписывают команды на доску по 8 областям, только потом показать слайды-шпаргалки |
| 0:35–0:40 | Легенда лаборатории | Разбить на пары, показать `check.sh` |
| 0:40–1:25 | Тикеты 1–5 | Подсказки давать по уровням (см. ниже), не раньше чем через 10 минут застоя |
| 1:25–1:40 | health-check | Кто не успел — доделывает дома |
| 1:40–1:55 | Разбор | Пары по очереди рассказывают по одному тикету: симптом → команда → причина → исправление |
| 1:55–2:00 | Выходной квиз, домашка | |

Если не хватает времени, тикет 5 переносится в домашнее задание.

## Ответы на входной квиз

1. Владелец rwx, группа r-x, остальные ничего → `chmod 750`.
2. `> file` перенаправляет только stdout; `> file 2>&1` — stdout и stderr в один файл. Порядок важен: `2>&1 > file` работает иначе.
3. `/etc/passwd` — пользователи, `/etc/shadow` — хэши паролей. `visudo` проверяет синтаксис перед сохранением; сломанный sudoers лишает всех sudo.
4. Hard link — ещё одно имя того же inode, работает в пределах одной ФС, оригинал «не удаляется», пока есть ссылки. Symlink — файл с путём; если удалить оригинал, ссылка становится битой.
5. `systemctl status <svc>` и `journalctl -u <svc> -n 50`.
6. Кончились inode (`df -i`) — либо место занято удалённым, но ещё открытым файлом. Второй вариант — бонус для сильных.
7. Шлёт SIGKILL: процесс убивается ядром сразу, без возможности завершиться корректно (сохранить данные, закрыть соединения). Сначала `kill` (SIGTERM).
8. Каждые 15 минут с 02:00 до 02:45, с понедельника по пятницу.
9. `enable` — автозапуск при загрузке (симлинк в target), `start` — запустить сейчас. `enable --now` делает оба.
10. Гибко управлять дисками: расширять тома онлайн, объединять диски. `lvextend -r` расширяет LV и сразу файловую систему.

## Решения тикетов

### Тикет 1. Диски

Два разных loop-раздела с разными причинами.

**`/srv/data` — кончилось место**
- `df -h` → `/srv/data` 100 %
- `mount | grep srv`, `cat /etc/fstab` → видно, что это образы в `/srv/images`
- `du -sh /srv/data/*` → `du -sh /srv/data/app/logs/*` ничего не показывает, потому что большой файл в скрытом каталоге
- `du -ah /srv/data | sort -h | tail` или `ls -la /srv/data/app/logs` → находим `.archive/`
- Исправление: `rm /srv/data/app/logs/.archive/*` (или сжать и вынести — обсудить)

**`/srv/cache` — кончились inode**
- `df -h` → места полно; `df -i` → 100 %
- `find /srv/cache -type f | wc -l` → около 1000 файлов в `sessions/`
- Исправление: `find /srv/cache/sessions -type f -delete`
- Обсудить: в жизни это делают по возрасту — `find ... -mmin +60 -delete` по cron

**Уровни подсказок:** (1) «Сколько тут разделов и откуда они?» (2) «Чем `df -h` отличается от `df -i`?» (3) «`ls -la` показывает скрытые каталоги».

### Тикет 2. webapp

Две поломки, они проявляются по очереди.
- `systemctl status webapp` → `status=200/CHDIR`, сервис перезапускается каждые 3 секунды
- `journalctl -u webapp -n 20` → `Changing to the requested working directory failed: Permission denied`
- `grep -E 'User|WorkingDirectory' /etc/systemd/system/webapp.service` → `User=webapp`
- `ls -ld /opt/webapp` → `drwx------ root root`
- Исправление 1: `chown -R webapp:webapp /opt/webapp` (или `chmod 755 /opt/webapp`)
- Следом `status=203/EXEC`: `ls -l /opt/webapp/bin/start.sh` → нет `x`
- Исправление 2: `chmod +x /opt/webapp/bin/start.sh`
- Сервис поднимется сам за счёт `Restart=on-failure`, либо `systemctl restart webapp`
- Проверка: `curl localhost:8080`, `ss -tulpn | grep 8080`

Хороший вопрос на разборе: почему не стоит «чинить» это через `User=root`?

### Тикет 3. Бэкап

Тоже две поломки.
- `ls /etc/cron.d/` → `backup`; `cat /etc/cron.d/backup`
- `journalctl -u cron --since "10 min ago"` (или `grep CRON /var/log/syslog`) → задача запускается, вывод выбрасывается (`No MTA installed, discarding output`)
- Отладка: добавить в cron-строку `>> /var/log/backup-cron.log 2>&1`, подождать 2 минуты
- Поломка 1: `Permission denied` → `chmod +x /usr/local/bin/backup.sh`
- Поломка 2: `rotate-backups: command not found`. Руками команда работает, потому что `/opt/tools/bin` добавлен в PATH через `/etc/profile.d/tools.sh`, а cron его не читает. Из-за `set -e` скрипт падает до записи в `backup.log`, хотя архив уже создан — это хорошая ловушка.
- Исправление: полный путь `/opt/tools/bin/rotate-backups` в скрипте, или строка `PATH=/usr/local/bin:/usr/bin:/bin:/opt/tools/bin` в начале `/etc/cron.d/backup`
- Проверка: `tail /var/log/backup.log`, `ls /var/backups/etc/`

Быстрая проверка без ожидания: `sudo env -i /bin/sh -c /usr/local/bin/backup.sh` — запуск в «пустом» окружении, примерно как у cron.

### Тикет 4. report-gen

- `top` или `ps aux --sort=-%cpu | head` → `report-gen` около 100 % одного ядра
- `kill <PID>` помогает, но через минуту процесс возвращается
- Ищем, кто запускает: `ps -o pid,ppid,cmd -p <PID>`, у нового экземпляра PPID — процесс cron (`ps -p <PPID>`)
- `grep -r report-gen /etc/cron* /var/spool/cron` → `/etc/cron.d/reports`
- Исправление: закомментировать или удалить `/etc/cron.d/reports`, затем `pkill report-gen`
- Бонус: `ls -l /usr/local/bin/report-gen`, `md5sum /usr/local/bin/report-gen /usr/bin/yes` — это переименованный `yes`. Хороший повод поговорить о том, что имя процесса ничего не гарантирует.

### Тикет 5. Стажёр

```bash
useradd -m -s /bin/bash intern
usermod -aG developers,sudo intern
passwd intern                       # для sudo
# ключ: студент генерирует на своей машине ssh-keygen -t ed25519
mkdir -p /home/intern/.ssh
nano /home/intern/.ssh/authorized_keys   # вставить публичный ключ
chown -R intern:intern /home/intern/.ssh
chmod 700 /home/intern/.ssh
chmod 600 /home/intern/.ssh/authorized_keys
# общий каталог
chown root:developers /srv/project
chmod 2775 /srv/project
# проверка SGID
sudo -u intern touch /srv/project/test && ls -l /srv/project
```

Частые ошибки: `usermod -G` без `-a` (стирает прежние группы); неверный владелец `.ssh`; забыли, что группы применяются только при новом входе.

## health-check: эталонное решение

```bash
#!/bin/bash
LOG=/var/log/healthcheck.log
STATUS=0
MSG=""

while read -r target pcent ipcent; do
  p=${pcent%\%}; i=${ipcent%\%}
  [[ $i == "-" ]] && i=0
  if (( p > 80 || i > 80 )); then
    MSG+="WARN $target: disk ${p}% inodes ${i}%; "
    STATUS=1
  fi
done < <(df --output=target,pcent,ipcent -x tmpfs -x devtmpfs -x squashfs -x overlay | tail -n +2)

MEM=$(free -m | awk '/^Mem:/ {print $7}')
MSG+="mem_available=${MEM}MB; "

if systemctl is-active --quiet webapp; then
  MSG+="webapp=active"
else
  MSG+="webapp=DOWN"
  STATUS=1
fi

echo "$(date '+%F %T') status=$STATUS $MSG" >> "$LOG"
exit $STATUS
```

Установка в cron:
```bash
chmod +x /usr/local/bin/healthcheck.sh
echo '*/5 * * * * root /usr/local/bin/healthcheck.sh' > /etc/cron.d/healthcheck
```

Проверка: `/usr/local/bin/healthcheck.sh; echo $?` — до починки тикетов должно быть `1`, после — `0`.

## Ответы на выходной квиз

1. `df -i`
2. Нет прав на выполнение; урезанный PATH или нет переменных окружения; относительные пути; вывод никуда не пишется, поэтому ошибку не видно.
3. `ps -o pid,ppid,cmd -p <PID>`, затем посмотреть процесс с этим PPID; `pstree -p`.

## После урока

`sudo bash reset.sh` на каждой ВМ, если ВМ дальше нужны чистыми. Если студенты доделывают дома, откат не делать.
