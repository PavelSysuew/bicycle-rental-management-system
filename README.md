# bicycle-rental-management-system

База данных и система управления сетью пунктов проката велосипедов, включающая бронирование, выдачу и возврат велосипедов, управление тарифами, платежами, техническим обслуживанием, ремонтом и персоналом.

## Запуск локальной демонстрации

В PostgreSQL должны быть созданы таблицы из `database/create_database.sql` и загружены тестовые записи из `database/data.sql`. Команду создания базы выполняют отдельно от команд `CREATE TABLE`.

Выполни из корня проекта:

```bash
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m uvicorn app:app
```

Открой `http://127.0.0.1:8000/login`. Внизу страницы указаны публичные пароли шести демонстрационных профилей для локальной работы с вымышленными данными. Для PostgreSQL используется отдельная роль `bicycle_web` со своим паролем.

## Настройка роли PostgreSQL

При первом запуске открой `psql` от имени администратора:

```bash
sudo -u postgres psql -X -d bicycle_rental
```

```sql
CREATE ROLE bicycle_web LOGIN;
GRANT CONNECT ON DATABASE bicycle_rental TO bicycle_web;
```

Введи `\password bicycle_web` и задай пароль, затем выйди командой `\q`. Если роль уже есть, пропусти её создание.

Выдай приложению права, необходимые для каталога, кабинетов, бронирования и поддержки:

```bash
sudo -u postgres psql -X -d bicycle_rental -v ON_ERROR_STOP=1 -f - < database/web_permissions.sql
```

Храни пароль роли в `~/.pgpass` с правами `600`. Формат строки:

```text
127.0.0.1:5432:bicycle_rental:bicycle_web:ПАРОЛЬ_РОЛИ
```

По умолчанию приложение подключается к `bicycle_rental` на `127.0.0.1:5432`. Если адрес или имя базы отличаются, задай `DATABASE_URL` перед запуском. Права роли PostgreSQL и права пользователя в веб-приложении настраиваются отдельно.
