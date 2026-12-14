# bicycle-rental-management-system
База данных и система управления сетью пунктов проката велосипедов, включающая бронирование, выдачу и возврат велосипедов, управление тарифами, платежами, техническим обслуживанием, ремонтом и персоналом.

## Основные команды

Структура репозитория
```
database/
    create_database.sql - создание таблиц в уже открытой базе
    data.sql - заполнение таблиц данными

docs/ - файлы со схемами, заданием и прочими файлами (дополнительными)
    
templates/ - HTML-шаблоны страниц
```

Запуск приложения
```
python -m uvicorn app:app
```


## Подключение к базе данных

### Открываем qsql от имени администратора

```
sudo -u postgres psql -X -d bicycle_rental
```

### Выдаём права доступа 

```sql
CREATE ROLE bicycle_web LOGIN;
GRANT CONNECT ON DATABASE bicycle_rental TO bicycle_web;
GRANT USAGE ON SCHEMA public TO bicycle_web;
GRANT SELECT ON TABLE public.bicycles, public.bicycle_types, public.stations
    TO bicycle_web;
```
- Разрешаем роли входить в PostgreSQL
- Даём доступ к базе
- Позволяем обращатья к объектам схемы
- Позволяем читать таблицы public.bicycles, public.bicycle_types, public.stations

По условию курсача мы должны выдавать минимальные права, необходимые в проекте


### Задаём пароль

```
\password bicycle_web
\q
```


### Сохраняем парол вне проекта

Открываем файл паролей
```
touch ~/.pgpass
chmod 600 ~/.pgpass
nano ~/.pgpass
```

**Мой пароль**: web1234

Вместо <ПАРОЛЬ> подставить пароль, который вводил в предыдушем разделе
```
127.0.0.1:5432:bicycle_rental:bicycle_web:<ПАРОЛЬ>>
```


### Запускаем приложение

```
export DATABASE_URL='postgresql://bicycle_web@127.0.0.1:5432/bicycle_rental'
.venv/bin/python -m uvicorn app:app
```

Uvicorn — это программа, которая запускает веб-сервер для нашего приложения.