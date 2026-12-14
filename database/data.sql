BEGIN;
INSERT INTO positions (name, description) VALUES
    ('network_manager', 'Управляет сетью пунктов проката'),
    ('station_administrator', 'Управляет одним пунктом проката'),
    ('rental_assistant', 'Оформляет выдачу и возврат велосипедов'),
    ('mechanic', 'Осматривает, обслуживает и ремонтирует велосипеды'),
    ('technical_support_specialist', 'Рассматривает запросы в техподдержку')
ON CONFLICT (name) DO NOTHING;
SELECT * FROM positions;
COMMIT;

BEGIN;
INSERT INTO bicycle_types (model, description) VALUES
    ('City 7', 'Городской велосипед'),
    ('Trail 29', 'Горный велосипед'),
    ('Touring 3', 'Туристический велосипед')
ON CONFLICT (model) DO NOTHING;
SELECT * FROM bicycle_types;
COMMIT;


BEGIN;
INSERT INTO tariffs (bicycle_type_id, hourly_rate, daily_rate, status)
VALUES
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
     300.00, 1400.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
     450.00, 2100.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'),
     400.00, 1800.00, 'active');
SELECT * FROM tariffs;
COMMIT;


BEGIN;
INSERT INTO stations (address, phone, opening_time, closing_time, status)
VALUES
    ('Учебный город, ул. Сосновая, 12', '+7 000 000-00-01', '09:00', '21:00', 'operational'),
    ('Учебный город, ул. Набережная, 5', '+7 000 000-00-02', '10:00', '20:00', 'operational')
ON CONFLICT (address) DO NOTHING;
SELECT * FROM stations;
COMMIT;


BEGIN;
INSERT INTO bicycles (
    station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status
)
VALUES
    (
        (SELECT station_id FROM stations WHERE address = 'Учебный город, ул. Сосновая, 12'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
        'TEST-CITY-001', DATE '2026-02-10', 22000.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE address = 'Учебный город, ул. Набережная, 5'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
        'TEST-TRAIL-001', DATE '2026-02-12', 34000.00, 'available'
    )
ON CONFLICT (serial_number) DO NOTHING;
SELECT * FROM bicycles;
COMMIT;


BEGIN;
INSERT INTO customers (forename, surname, middle_name, birth_date, phone, email)
VALUES
    ('Майя', 'Ли', NULL, DATE '1999-02-14', '+7 000 000-02-11', 'maya.li@example.com'),
    ('Денис', 'Морозов', 'Антонович', DATE '1987-06-23', '+7 000 000-02-06', NULL),
    ('Анна', 'Соколова', 'Игоревна', DATE '1994-09-17', '+7 000 000-02-01', 'anna.sokolova@example.com'),
    ('Ольга', 'Мельникова', NULL, DATE '1978-12-05', '+7 000 000-02-18', NULL),
    ('Марк', 'Рудин', NULL, DATE '2001-04-28', '+7 000 000-02-14', 'mark.rudin@example.com'),
    ('Дарья', 'Лебедева', 'Викторовна', DATE '2003-11-09', '+7 000 000-02-09', NULL),
    ('Олег', 'Воронов', 'Павлович', DATE '1981-05-30', '+7 000 000-02-04', 'oleg.voronov@example.com'),
    ('Алина', 'Смирнова', NULL, DATE '2005-07-12', '+7 000 000-02-16', NULL),
    ('Вера', 'Крылова', 'Олеговна', DATE '1989-01-21', '+7 000 000-02-05', 'vera.krylova@example.com'),
    ('Лев', 'Ким', NULL, DATE '1993-03-08', '+7 000 000-02-12', 'lev.kim@example.com'),
    ('Мила', 'Рябова', NULL, DATE '2006-08-03', '+7 000 000-02-20', NULL),
    ('Елена', 'Волкова', 'Романовна', DATE '1975-10-19', '+7 000 000-02-07', NULL),
    ('Илья', 'Орлов', 'Сергеевич', DATE '1997-07-26', '+7 000 000-02-02', 'ilya.orlov@example.com'),
    ('Тимур', 'Каримов', NULL, DATE '1990-12-11', '+7 000 000-02-17', NULL),
    ('София', 'Котова', NULL, DATE '2004-06-16', '+7 000 000-02-15', 'sofia.kotova@example.com'),
    ('Никита', 'Белов', 'Алексеевич', DATE '2000-09-02', '+7 000 000-02-10', NULL),
    ('Ян', 'Попов', NULL, DATE '1984-04-22', '+7 000 000-02-19', NULL),
    ('Марина', 'Белова', 'Андреевна', DATE '1985-11-13', '+7 000 000-02-03', 'marina.belova@example.com'),
    ('Роман', 'Зайцев', 'Ильич', DATE '1996-02-29', '+7 000 000-02-08', NULL),
    ('Нина', 'Власова', NULL, DATE '1969-08-25', '+7 000 000-02-13', 'nina.vlasova@example.com');
SELECT * FROM customers;
COMMIT;


BEGIN;
INSERT INTO employees (
    station_id, position_id, forename, surname, hire_date, salary, is_active
)
VALUES
    (
        (SELECT station_id FROM stations WHERE address = 'Учебный город, ул. Сосновая, 12'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Мария', 'Примерова', DATE '2025-11-10', 55000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE address = 'Учебный город, ул. Сосновая, 12'),
        (SELECT position_id FROM positions WHERE name = 'mechanic'),
        'Павел', 'Макетов', DATE '2025-12-01', 65000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE address = 'Учебный город, ул. Сосновая, 12'),
        (SELECT position_id FROM positions WHERE name = 'station_administrator'),
        'Елена', 'Учебная', DATE '2025-10-15', 75000.00, true
    );
SELECT * FROM employees;
COMMIT;



BEGIN;

INSERT INTO bicycle_types (model, description)
VALUES
    ('City 3',        'Городской велосипед с тремя скоростями'),
    ('Metro 8',       'Городской велосипед для ежедневных поездок'),
    ('Trail 27',      'Горный велосипед с колёсами 27,5 дюйма'),
    ('Forest 29',     'Горный велосипед с колёсами 29 дюймов'),
    ('Touring 8',     'Туристический велосипед с багажником'),
    ('Road 16',       'Шоссейный велосипед'),
    ('Gravel 10',     'Велосипед для асфальта и грунта'),
    ('Folding 6',     'Складной городской велосипед'),
    ('Cargo 7',       'Грузовой велосипед'),
    ('Electric City', 'Городской электровелосипед');

INSERT INTO tariffs (bicycle_type_id, hourly_rate, daily_rate, status)
SELECT bt.bicycle_type_id, rates.hourly_rate, rates.daily_rate, 'active'
FROM (VALUES
    ('City 3',        260.00, 1200.00),
    ('Metro 8',       320.00, 1500.00),
    ('Trail 27',      420.00, 1950.00),
    ('Forest 29',     480.00, 2250.00),
    ('Touring 8',     410.00, 1850.00),
    ('Road 16',       520.00, 2450.00),
    ('Gravel 10',     490.00, 2300.00),
    ('Folding 6',     270.00, 1250.00),
    ('Cargo 7',       560.00, 2700.00),
    ('Electric City', 690.00, 3300.00)
) AS rates (model, hourly_rate, daily_rate)
JOIN bicycle_types AS bt ON bt.model = rates.model;

INSERT INTO stations (address, phone, opening_time, closing_time, status)
VALUES
    ('Учебный город, ул. Парковая, 8',    '+7 000 000-00-03', '08:00', '20:00', 'operational'),
    ('Учебный город, ул. Озёрная, 14',   '+7 000 000-00-04', '09:00', '21:00', 'operational'),
    ('Учебный город, ул. Вокзальная, 3', '+7 000 000-00-05', '07:00', '22:00', 'operational');

INSERT INTO bicycles (
    station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status
)
SELECT
    s.station_id,
    bt.bicycle_type_id,
    'TEST-EXP-' || s.station_id || '-' || bt.bicycle_type_id || '-' || copies.number,
    DATE '2026-03-10',
    30000.00,
    'available'
FROM stations AS s
CROSS JOIN bicycle_types AS bt
CROSS JOIN generate_series(1, 2) AS copies (number)
WHERE s.phone IN (
    '+7 000 000-00-01', '+7 000 000-00-02', '+7 000 000-00-03',
    '+7 000 000-00-04', '+7 000 000-00-05'
)
AND bt.model IN (
    'City 3', 'Metro 8', 'Trail 27', 'Forest 29', 'Touring 8',
    'Road 16', 'Gravel 10', 'Folding 6', 'Cargo 7', 'Electric City'
);

INSERT INTO employees (
    station_id, position_id, forename, surname, hire_date, salary, is_active
)
SELECT s.station_id, p.position_id, staff.forename, staff.surname,
       DATE '2026-03-01', staff.salary, true
FROM (VALUES
    ('+7 000 000-00-01', 'rental_assistant', 'Артём', 'Берестов', 56000.00),

    ('+7 000 000-00-02', 'rental_assistant', 'Ирина', 'Дубова',    55000.00),
    ('+7 000 000-00-02', 'rental_assistant', 'Кирилл', 'Лесной',  56000.00),
    ('+7 000 000-00-02', 'mechanic', 'Вадим', 'Речной',          66000.00),
    ('+7 000 000-00-02', 'station_administrator', 'Светлана', 'Боровая', 76000.00),

    ('+7 000 000-00-03', 'rental_assistant', 'Полина', 'Кедрова', 55000.00),
    ('+7 000 000-00-03', 'rental_assistant', 'Дмитрий', 'Северин', 57000.00),
    ('+7 000 000-00-03', 'mechanic', 'Антон', 'Луговой',          67000.00),
    ('+7 000 000-00-03', 'station_administrator', 'Оксана', 'Яровая', 77000.00),

    ('+7 000 000-00-04', 'rental_assistant', 'Ксения', 'Зорина',  56000.00),
    ('+7 000 000-00-04', 'rental_assistant', 'Егор', 'Вересов',  55000.00),
    ('+7 000 000-00-04', 'mechanic', 'Станислав', 'Рябинин',     68000.00),
    ('+7 000 000-00-04', 'station_administrator', 'Наталья', 'Осипова', 78000.00),

    ('+7 000 000-00-05', 'rental_assistant', 'Алёна', 'Рощина',   57000.00),
    ('+7 000 000-00-05', 'rental_assistant', 'Глеб', 'Лукин',     56000.00),
    ('+7 000 000-00-05', 'mechanic', 'Матвей', 'Каменев',        69000.00),
    ('+7 000 000-00-05', 'station_administrator', 'Юлия', 'Зимина', 79000.00),

    (NULL, 'network_manager', 'Алексей', 'Горский', 125000.00),
    (NULL, 'technical_support_specialist', 'Татьяна', 'Надёжина', 72000.00),
    (NULL, 'technical_support_specialist', 'Николай', 'Ветров',   74000.00),
    (NULL, 'technical_support_specialist', 'Любовь', 'Звездина',  73000.00)
) AS staff (station_phone, position_name, forename, surname, salary)
JOIN positions AS p ON p.name = staff.position_name
LEFT JOIN stations AS s ON s.phone = staff.station_phone;

COMMIT;


DROP TABLE employees;