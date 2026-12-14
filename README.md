# bicycle-rental-management-system
База данных и система управления сетью пунктов проката велосипедов, включающая бронирование, выдачу и возврат велосипедов, управление тарифами, платежами, техническим обслуживанием, ремонтом и персоналом.



```
database/
    drop_tables.sql - удаление таблиц проекта и их данных
    create_database.sql - создание таблиц в уже открытой базе
    data.sql - заполнение таблиц тестовыми данными
```

Для первого запуска отдельно выполни `CREATE DATABASE bicycle_rental;` и подключись к этой базе. Затем выполни `create_database.sql` и `data.sql`.


python -m uvicorn app:app - запуск приложения


## Подключение к базе данных

### Открываем qsql от имени администратора

`sudo -u postgres psql -X -d bicycle_rental` - 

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