# Актуальная схема базы данных

Источник: `Схема базы данных.canvas`. Ниже приведены 14 таблиц, их поля, перечисления и связи. Согласованные параметры SQL приведены в описаниях таблиц и в `DECISIONS.md`.

Согласованы PK `bicycle_types.bicycle_type_id` и `requests.request_id`. Остальные идентификаторы сущностей по смыслу — кандидаты на PK. См. `OPEN_QUESTIONS.md`.

## `RENTALS`

RENTALS - прокаты

| Поле | Описание из Canvas |
|---|---|
| `rental_id` | — |
| `customer_id` | — |
| `bicycle_id` | — |
| `station_id` | пункт проката |
| `start` | начало использования |
| `planned_end` | предполагаемое окончание |
| `actual_end` | фактическое окончание |
| `issued_by` | выдан кем |
| `accepted_by` | принят кем |
| `status` | статус проката |

Значения `status`:

1.  booked - забронирован
2. active - оформлен прокат (находится в прокате)
3. cancelled - отменена бронь
4. completed - завершён

## `BICYCLES`

BICYCLES - конкретные велосипеды

| Поле | Описание из Canvas |
|---|---|
| `bicycle_id` | — |
| `station_id` | — |
| `bicycle_type_id` | — |
| `serial_number` | — |
| `purchase_date` | дата приобретения |
| `purchase_price` | — |
| `status` | — |

Значения `status`:

1. available - готов к выдаче
2. under_maintenance - на обслуживании
3. under_inspection - на техническом осмотре
4. under_repair - в ремонте
5. rented - в прокате
6. written_off - списан

## `CUSTOMERS`

CUSTOMERS - клиенты

| Поле | Описание из Canvas |
|---|---|
| `customer_id` | — |
| `forename` | — |
| `surname` | — |
| `middle_name` | — |
| `birth_date` | — |
| `phone` | — |
| `email` | — |
| `created_at` | дата регистрации (дата создания аккаунта в сервисе) |

## `BICYCLE_TYPES`

BICYCLE_TYPES - типы велосипедов

| Поле | Описание из Canvas |
|---|---|
| `bicycle_type_id` | — |
| `model` | модель велосипеда |
| `description` | описание велосипеда |

Согласованные параметры SQL: `bicycle_type_id` — `integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY`, `model` — `text NOT NULL UNIQUE`, `description` — необязательный `text`.

## `PAYMENTS`

PAYMENTS - платежи клиента по тарифу, штрафу за несвоевременный возврат

| Поле | Описание из Canvas |
|---|---|
| `payment_id` | — |
| `rental_id` | — |
| `tariff_id` | — |
| `type` | тип платежа |
| `method` | способ оплаты |
| `cost` | стоимость (в руб.) выбранного временного слота |
| `status` | статус оплаты |
| `paid_at` | во сколько оплачен |

Значения `type`:

1. rental_fee - оплата проката по тарифу
2. late_return_penalty - штраф за несвоевременный возврат

Значения `method`:

1. cash - наличные
2. bank_card - банковская карта
3. bank_transfer - банковский перевод
4. qr_code - оплата по QR-  коду

Значения `status`:

1. paid - оплачен
2. awaiting_payment - ожидает оплаты
3. overdue - просрочен

## `TARIFFS`

TARIFFS - тарифы

| Поле | Описание из Canvas |
|---|---|
| `tariff_id` | — |
| `bicycle_type_id` | — |
| `hourly_rate` | почасовой тариф |
| `daily_rate` | тариф на день |
| `status` | — |

Значения `status`:

1. active - активен, действует
2. archived - архивный, больше не действует

## `DAMAGE_CASES`

DAMAGE_CASES - случаи повреждения (зафиксированы механиком). Каждое отдельное повреждение - отдельная строка

| Поле | Описание из Canvas |
|---|---|
| `damage_case_id` | — |
| `service_job_id` | — |
| `description` | подробное описание поломки |
| `cause` | причина поломки |
| `responsibility` | ответственный за поломку |
| `status` | — |

Значения `responsibility`:

1. customer - клиент
2. company - компания

Значения `status`:

1. approved - одобрено администратором
2. rejected - отклонено администратором
3. pending - ожидает рассмотрения

## `DAMAGE_PAYMENTS`

DAMAGE_PAYMENTS- платежи за поломку (повреждение)

| Поле | Описание из Canvas |
|---|---|
| `damage_payment_id` | — |
| `damage_case_id` | — |
| `method` | способ оплаты |
| `cost` | величина (в руб.) оплаты |
| `status` | статус оплаты |
| `paid_at` | во сколько оплачен |

Значения `method`:

1. cash - наличные
2. bank_card - банковская карта
3. bank_transfer - банковский перевод
4. qr_code - оплата по QR-  коду

Значения `status`:

1. paid - оплачен
2. awaiting_payment - ожидает оплаты
3. overdue - просрочен

## `SERVICE_JOBS`

SERVICE_JOBS - технические работы по обслуживанию, осмотру и поиска повреждений

| Поле | Описание из Canvas |
|---|---|
| `service_job_id` | — |
| `bicycle_id` | — |
| `employee_id` | кто выполнил работу |
| `job_type` | вид работы |
| `started_at` | начало работ (в дд::чч::мм) |
| `finished_at` | время окончания работ (в дд::чч::мм) |
| `status` | — |

Значения `job_type`:

1. inspection - технический осмотр
2. scheduled_maintenance - плановое техническое обслуживание
3. repair - ремонт

Значения `status`:

1. pending - ожидает начала
2. in_progress - в процессе выполнения
3. completed - работа завершена

## `EMPLOYEES`

EMPLOYEES - сотрудники

| Поле | Описание из Canvas |
|---|---|
| `employee_id` | — |
| `station_id` | — |
| `position_id` | его должность |
| `forename` | — |
| `surname` | — |
| `middle_name` | отчество |
| `birth_date` | — |
| `phone` | — |
| `email` | — |
| `hire_date` | дата приёма на работу |
| `salary` | заработаная плата (в руб.) |
| `is_active` | трудоустроен ли сейчас |

## `STATIONS`

STATIONS - пункты проката

| Поле | Описание из Canvas |
|---|---|
| `station_id` | — |
| `address` | адрес пункта проката |
| `phone` | — |
| `opening_time` | время открытия |
| `closing_time` | время закрытия |
| `status` | — |

Значения `status`:

1. operational - работе
2. temporarily_closed - временно закрыт
3. permanently_closed - закрыт навсегда

## `WRITE_OFF_REQUESTS`

WRITE_OFF_REQUESTS - запросы на списание

| Поле | Описание из Canvas |
|---|---|
| `write_off_request_id` | — |
| `bicycle_id` | — |
| `requested_by` | кем создан запрос (каким механиком) |
| `reason` | текст (причина списания) |
| `requested_at` | дата создания заявки |
| `decided_by` | кем принята заявка (каким администратором) |
| `decided_at` | когда принята заявка |
| `decision_note` | примечание к решению |
| `status` | статус заявки |

Значения `status`:

1. pending - ожидает рассмотрения
2. approved - одобрена
3. rejected - отклонёна
4. cancelled - отменёна

## `REQUESTS`

REQUESTS - запросы

| Поле | Описание из Canvas |
|---|---|
| `request_id` | идентификатор запроса (PK) |
| `sent_by_customer_id` | клиент, отправивший запрос |
| `sent_by_employee_id` | сотрудник, отправивший запрос |
| `received_by` | кто получает |
| `text` | само сообщение (запрос) |
| `status` | статус запроса |
| `response` | обратная связь |

У запроса заполняется ровно одно из двух полей отправителя.

Значения `status`:

1. pending - ожидает рассмотрения
2. approved - одобрен
3. rejected - отклонён
4. cancelled - отменён

## `POSITIONS`

POSITIONS - должности

| Поле | Описание из Canvas |
|---|---|
| `position_id` | — |
| `name` | название должности: |
| `description` | — |

Значения `name`:

1. network_manager - управляющий сетью проката
2. station_administrator - администратор пункта проката
3. rental_assistant - сотрудник пункта проката
4. mechanic - механик
5. technical_support_specialist - специалист технической поддержки

# Связи

Ниже — линии между полями, прочитанные из Canvas и записанные в предполагаемом направлении FK → PK по смыслу. Для `TARIFFS.bicycle_type_id` исходная линия нарисована в обратном направлении. Это описание связей, а не утверждение о реализованных ограничениях PostgreSQL.

| Внешний ключ (предполагаемый) | Целевое поле |
|---|---|
| `RENTALS.customer_id` | `CUSTOMERS.customer_id` |
| `RENTALS.station_id` | `STATIONS.station_id` |
| `SERVICE_JOBS.bicycle_id` | `BICYCLES.bicycle_id` |
| `PAYMENTS.tariff_id` | `TARIFFS.tariff_id` |
| `TARIFFS.bicycle_type_id` | `BICYCLE_TYPES.bicycle_type_id` |
| `PAYMENTS.rental_id` | `RENTALS.rental_id` |
| `RENTALS.bicycle_id` | `BICYCLES.bicycle_id` |
| `BICYCLES.bicycle_type_id` | `BICYCLE_TYPES.bicycle_type_id` |
| `DAMAGE_CASES.service_job_id` | `SERVICE_JOBS.service_job_id` |
| `DAMAGE_PAYMENTS.damage_case_id` | `DAMAGE_CASES.damage_case_id` |
| `EMPLOYEES.station_id` | `STATIONS.station_id` |
| `EMPLOYEES.position_id` | `POSITIONS.position_id` |
| `SERVICE_JOBS.employee_id` | `EMPLOYEES.employee_id` |
| `RENTALS.issued_by` | `EMPLOYEES.employee_id` |
| `RENTALS.accepted_by` | `EMPLOYEES.employee_id` |
| `WRITE_OFF_REQUESTS.bicycle_id` | `BICYCLES.bicycle_id` |
| `WRITE_OFF_REQUESTS.requested_by` | `EMPLOYEES.employee_id` |
| `WRITE_OFF_REQUESTS.decided_by` | `EMPLOYEES.employee_id` |
| `REQUESTS.sent_by_customer_id` | `CUSTOMERS.customer_id` |
| `REQUESTS.sent_by_employee_id` | `EMPLOYEES.employee_id` |
| `REQUESTS.received_by` | `EMPLOYEES.employee_id` |
| `BICYCLES.station_id` | `STATIONS.station_id` |

Лишняя линия: `RENTALS.accepted_by` → заголовок `RENTALS`; не является связью между полями. В Canvas также присутствует корректная линия `accepted_by` → `EMPLOYEES.employee_id`.

В схеме пока не отражены связь осмотра с конкретным прокатом, данные о возврате оплаты и о замене забронированного велосипеда.
