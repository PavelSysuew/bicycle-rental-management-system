-- Вымышленные данные для пустой схемы.
-- Первичные ключи создаёт IDENTITY. Внешние ключи находятся подзапросами.
BEGIN;
INSERT INTO bicycle_types (model, description)
VALUES
    ('City 7', 'Городской велосипед, 28 дюймов, семь скоростей'),
    ('Trail 29', 'Горный велосипед с передней амортизацией'),
    ('Touring 3', 'Туристический велосипед с багажником'),
    ('City 3', 'Городской велосипед с планетарной втулкой'),
    ('Metro 8', 'Городской велосипед с крыльями и освещением'),
    ('Trail 27', 'Горный велосипед, колёса 27,5 дюйма'),
    ('Forest 29', 'Горный велосипед с гидравлическими тормозами'),
    ('Touring 8', 'Туристический велосипед с креплениями для сумок'),
    ('Road 16', 'Шоссейный велосипед с алюминиевой рамой'),
    ('Gravel 10', 'Велосипед для асфальта и грунтовых дорог'),
    ('Folding 6', 'Складной велосипед, колёса 20 дюймов'),
    ('Cargo 7', 'Грузовой велосипед с передней платформой'),
    ('Electric City', 'Электровелосипед с аккумулятором 400 Вт·ч');
SELECT * FROM bicycle_types;
COMMIT;


BEGIN;
INSERT INTO stations (address, phone, opening_time, closing_time, status)
VALUES
    ('г. Берегорск, ул. Сосновая, 12', '+7 (000) 201-14-51', '09:00', '21:00', 'operational'),
    ('г. Берегорск, ул. Набережная, 5', '+7 (000) 201-14-52', '10:00', '20:00', 'operational'),
    ('г. Берегорск, ул. Парковая, 8', '+7 (000) 201-14-53', '08:00', '20:00', 'operational'),
    ('г. Берегорск, ул. Озёрная, 14', '+7 (000) 201-14-54', '09:00', '21:00', 'temporarily_closed'),
    ('г. Берегорск, ул. Вокзальная, 3', '+7 (000) 201-14-55', '07:00', '22:00', 'operational');
SELECT * FROM stations;
COMMIT;


BEGIN;
INSERT INTO positions (name, description)
VALUES
    ('network_manager', 'Управляет сетью пунктов проката'),
    ('station_administrator', 'Управляет пунктом проката'),
    ('rental_assistant', 'Выдаёт и принимает велосипеды'),
    ('mechanic', 'Осматривает, обслуживает и ремонтирует велосипеды'),
    ('technical_support_specialist', 'Рассматривает запросы в техподдержку');
SELECT * FROM positions;
COMMIT;


BEGIN;
INSERT INTO customers (forename, surname, middle_name, birth_date, phone, email, created_at)
VALUES
    ('Анна', 'Соколова', 'Игоревна', '1994-09-17', '+7 (000) 621-43-08', 'anna.sokolova@example.com', '2025-08-03 14:31+03'),
    ('Майя', 'Ли', NULL, '1999-02-14', '+7 (000) 818-27-53', 'maya.li@example.org', '2026-03-19 10:17+03'),
    ('Денис', 'Морозов', 'Антонович', '1987-06-23', '+7 (000) 273-60-45', NULL, '2025-04-12 09:44+03'),
    ('Ольга', 'Мельникова', NULL, '1978-12-05', '+7 (000) 910-38-16', NULL, '2024-07-06 17:20+03'),
    ('Марк', 'Рудин', NULL, '2001-04-28', '+7 (000) 346-75-29', 'mark.rudin@example.com', '2026-05-01 09:12+03'),
    ('Дарья', 'Лебедева', 'Викторовна', '2003-11-09', '+7 (000) 580-13-86', NULL, '2026-07-15 18:29+03'),
    ('Олег', 'Воронов', 'Павлович', '1981-05-30', '+7 (000) 743-05-62', 'oleg.voronov@example.org', '2024-05-24 13:15+03'),
    ('Алина', 'Смирнова', NULL, '2005-07-12', '+7 (000) 439-21-76', NULL, '2026-08-11 20:08+03'),
    ('Вера', 'Крылова', 'Олеговна', '1989-01-21', '+7 (000) 202-96-31', 'vera.krylova@example.com', '2025-11-09 11:05+03'),
    ('Лев', 'Ким', NULL, '1993-03-08', '+7 (000) 695-18-04', 'lev.kim@example.org', '2024-06-17 16:40+03'),
    ('Мила', 'Рябова', NULL, '2006-08-03', '+7 (000) 328-74-90', NULL, '2026-09-02 12:32+03'),
    ('Елена', 'Волкова', 'Романовна', '1975-10-19', '+7 (000) 874-33-52', NULL, '2025-02-13 08:51+03'),
    ('Илья', 'Орлов', 'Сергеевич', '1997-07-26', '+7 (000) 513-86-44', 'ilya.orlov@example.com', '2026-04-05 13:39+03'),
    ('Тимур', 'Каримов', NULL, '1990-12-11', '+7 (000) 427-30-18', NULL, '2024-09-21 17:55+03'),
    ('София', 'Котова', NULL, '2004-06-16', '+7 (000) 782-49-67', 'sofia.kotova@example.org', '2026-06-08 10:10+03'),
    ('Никита', 'Белов', 'Алексеевич', '2000-09-02', '+7 (000) 165-72-40', NULL, '2025-07-25 16:00+03'),
    ('Ян', 'Попов', NULL, '1984-04-22', '+7 (000) 963-08-25', NULL, '2026-02-14 09:16+03'),
    ('Марина', 'Белова', 'Андреевна', '1985-11-13', '+7 (000) 309-55-82', 'marina.belova@example.com', '2025-10-05 11:21+03'),
    ('Роман', 'Зайцев', 'Ильич', '1996-02-29', '+7 (000) 852-37-64', NULL, '2026-11-07 15:43+03'),
    ('Нина', 'Власова', NULL, '1969-08-25', '+7 (000) 170-64-39', 'nina.vlasova@example.org', '2024-12-01 12:19+03');
SELECT * FROM customers;
COMMIT;


BEGIN;
INSERT INTO tariffs (bicycle_type_id, hourly_rate, daily_rate, status)
VALUES
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'), 300.00, 1400.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'), 450.00, 2100.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'), 400.00, 1800.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'), 260.00, 1200.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Metro 8'), 320.00, 1500.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'), 420.00, 1950.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'), 480.00, 2250.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'), 410.00, 1850.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'), 520.00, 2450.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'), 490.00, 2300.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'), 270.00, 1250.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Cargo 7'), 560.00, 2700.00, 'active'),
    ((SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'), 690.00, 3300.00, 'active');
SELECT * FROM tariffs;
COMMIT;


BEGIN;
INSERT INTO bicycles (station_id, bicycle_type_id, serial_number, purchase_date, purchase_price, status)
VALUES
    -- Сосновая
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
        'C7N25K037148', '2025-03-14', 23990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
        'TR29M25A06472', '2025-05-02', 38750.00, 'rented'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'),
        'TX3B24H01836', '2024-08-21', 32900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3X25M01962', '2025-04-17', 21490.00, 'under_inspection'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Metro 8'),
        'MT8P25A05681', '2025-05-07', 26950.00, 'under_repair'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'),
        'TR27S19H02418', '2019-09-03', 27500.00, 'written_off'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'),
        'FR29H24D08736', '2024-05-21', 45990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8K25M05038', '2025-07-19', 39800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'),
        'RD16P26C08321', '2026-04-03', 57990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'),
        'GV10E25L03672', '2025-09-12', 53400.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'),
        'FL6M24K05261', '2024-06-27', 24800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Cargo 7'),
        'CG7R25N01687', '2025-08-05', 64790.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4W26B01245', '2026-03-11', 89990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3X25M01985', '2025-04-17', 21490.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Metro 8'),
        'MT8P25A05712', '2025-05-07', 26950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'),
        'TR27Q26H05274', '2026-04-23', 36300.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'),
        'FR29H24D08741', '2024-05-21', 45990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8N26B02736', '2026-05-13', 42800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'),
        'RD16P26C08346', '2026-04-03', 57990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'),
        'GV10E25L03715', '2025-09-12', 53400.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'),
        'FL6S25C01753', '2025-05-15', 26150.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4W26B01421', '2026-03-11', 89990.00, 'available'
    ),
    -- Набережная
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
        'C7N24D061768', '2024-06-14', 22500.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
        'TR29M25A06637', '2025-05-02', 38750.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'),
        'TX3B24H01894', '2024-08-21', 32900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3R24D01683', '2024-04-19', 20500.00, 'under_maintenance'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Metro 8'),
        'MT8K26D08724', '2026-04-14', 28650.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'),
        'TR27Q26H05299', '2026-04-23', 36300.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'),
        'FR29N23B06819', '2023-08-24', 41990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8N26B02758', '2026-05-13', 42800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'),
        'RD16H25M03216', '2025-04-11', 54900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'),
        'GV10L26F07214', '2026-06-02', 55950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'),
        'FL6M24K05302', '2024-06-27', 24800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Cargo 7'),
        'CG7R25N01703', '2025-08-05', 64790.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4F25L04218', '2025-06-17', 83990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
        'C7N25K037205', '2025-03-14', 23990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3R24D01719', '2024-04-19', 20500.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Metro 8'),
        'MT8K26D08769', '2026-04-14', 28650.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'),
        'FR29T26D05146', '2026-05-21', 48800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'),
        'RD16H25M03279', '2025-04-11', 54900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'),
        'FL6S25C01806', '2025-05-15', 26150.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4W26B01465', '2026-03-11', 89990.00, 'available'
    ),
    -- Парковая
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
        'C7N25K037268', '2025-03-14', 23990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
        'TR29L26F07513', '2026-04-16', 41900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'),
        'TX3R25B02864', '2025-05-15', 35200.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3X25M02015', '2025-04-17', 21490.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Metro 8'),
        'MT8P25A05761', '2025-05-07', 26950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'),
        'TR27Q26H05341', '2026-04-23', 36300.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'),
        'FR29T26D05183', '2026-05-21', 48800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8K25M05092', '2025-07-19', 39800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'),
        'RD16P26C08403', '2026-04-03', 57990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'),
        'GV10L26F07272', '2026-06-02', 55950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'),
        'FL6S25C01859', '2025-05-15', 26150.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Cargo 7'),
        'CG7M26H02149', '2026-06-04', 67950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4F25L04307', '2025-06-17', 83990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
        'TR29L26F07564', '2026-04-16', 41900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'),
        'TX3R25B02887', '2025-05-15', 35200.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'),
        'TR27M25F02971', '2025-05-03', 34150.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8N26B02802', '2026-05-13', 42800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'),
        'GV10E25L03794', '2025-09-12', 53400.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Cargo 7'),
        'CG7M26H02183', '2026-06-04', 67950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4W26B01506', '2026-03-11', 89990.00, 'available'
    ),
    -- Озёрная
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
        'C7N24D062005', '2024-06-14', 22500.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
        'TR29M25A06701', '2025-05-02', 38750.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'),
        'TX3R25B02913', '2025-05-15', 35200.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3R24D01772', '2024-04-19', 20500.00, 'under_repair'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Metro 8'),
        'MT8K26D08801', '2026-04-14', 28650.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'),
        'TR27M25F03014', '2025-05-03', 34150.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'),
        'FR29T26D05216', '2026-05-21', 48800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8K25M05126', '2025-07-19', 39800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'),
        'RD16H25M03354', '2025-04-11', 54900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'),
        'GV10L26F07309', '2026-06-02', 55950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'),
        'FL6M24K05389', '2024-06-27', 24800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Cargo 7'),
        'CG7R25N01787', '2025-08-05', 64790.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4F25L04361', '2025-06-17', 83990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
        'TR29L26F07602', '2026-04-16', 41900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3X25M02084', '2025-04-17', 21490.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'),
        'FR29T26D05241', '2026-05-21', 48800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8K25M05189', '2025-07-19', 39800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'),
        'RD16P26C08461', '2026-04-03', 57990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'),
        'FL6S25C01927', '2025-05-15', 26150.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Cargo 7'),
        'CG7M26H02247', '2026-06-04', 67950.00, 'available'
    ),
    -- Вокзальная
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
        'C7N25K037514', '2025-03-14', 23990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 29'),
        'TR29L26F07659', '2026-04-16', 41900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'),
        'TX3R25B02976', '2025-05-15', 35200.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3R24D01823', '2024-04-19', 20500.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Metro 8'),
        'MT8K26D08867', '2026-04-14', 28650.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'),
        'TR27Q26H05420', '2026-04-23', 36300.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Forest 29'),
        'FR29T26D05298', '2026-05-21', 48800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8N26B02911', '2026-05-13', 42800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Road 16'),
        'RD16P26C08507', '2026-04-03', 57990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'),
        'GV10L26F07388', '2026-06-02', 55950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Folding 6'),
        'FL6S25C01972', '2025-05-15', 26150.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Cargo 7'),
        'CG7M26H02265', '2026-06-04', 67950.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4W26B01605', '2026-03-11', 89990.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 7'),
        'C7N24D062193', '2024-06-14', 22500.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 3'),
        'TX3B24H01971', '2024-08-21', 32900.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'City 3'),
        'CT3X25M02146', '2025-04-17', 21490.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Trail 27'),
        'TR27M25F03128', '2025-05-03', 34150.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Touring 8'),
        'TX8N26B02967', '2026-05-13', 42800.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Gravel 10'),
        'GV10E25L03873', '2025-09-12', 53400.00, 'available'
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT bicycle_type_id FROM bicycle_types WHERE model = 'Electric City'),
        'EC4W26B01689', '2026-03-11', 89990.00, 'available'
    );
SELECT * FROM bicycles;
COMMIT;


BEGIN;
INSERT INTO employees (
    station_id, position_id, forename, surname, middle_name, birth_date,
    phone, email, hire_date, salary, is_active
)
VALUES
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Мария', 'Голубева', 'Александровна', '1999-05-22', '+7 (000) 240-61-32', 'm.golubeva@example.com',
        '2025-11-10', 55000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Артём', 'Берестов', 'Дмитриевич', '2001-10-04', '+7 (000) 842-37-15', NULL, '2026-03-01', 56000.00,
        true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT position_id FROM positions WHERE name = 'mechanic'),
        'Павел', 'Мартынов', 'Вячеславович', '1988-06-17', '+7 (000) 609-84-51', 'p.martynov@example.com',
        '2025-12-01', 68000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        (SELECT position_id FROM positions WHERE name = 'station_administrator'),
        'Елена', 'Савина', 'Николаевна', '1982-03-08', '+7 (000) 495-27-68', 'e.savina@example.com',
        '2025-10-15', 83000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Ирина', 'Дубова', 'Олеговна', '1998-12-11', '+7 (000) 732-19-60', NULL, '2025-04-04', 57000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Кирилл', 'Анисимов', 'Сергеевич', '2002-02-26', '+7 (000) 910-46-23', 'k.anisimov@example.org',
        '2026-02-17', 55500.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT position_id FROM positions WHERE name = 'mechanic'),
        'Вадим', 'Речной', 'Петрович', '1990-08-15', '+7 (000) 394-60-87', 'v.rechnoy@example.org',
        '2024-07-26', 70500.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        (SELECT position_id FROM positions WHERE name = 'station_administrator'),
        'Светлана', 'Боровая', 'Романовна', '1986-01-19', '+7 (000) 651-83-24', 's.borovaya@example.com',
        '2025-02-12', 81500.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Полина', 'Кедрова', NULL, '2003-04-13', '+7 (000) 167-52-96', NULL, '2026-05-07', 55750.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Дмитрий', 'Северин', 'Евгеньевич', '1999-09-10', '+7 (000) 820-34-72', 'd.severin@example.com',
        '2025-06-17', 58000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT position_id FROM positions WHERE name = 'mechanic'),
        'Антон', 'Луговой', 'Игоревич', '1989-12-28', '+7 (000) 283-64-57', NULL, '2024-04-08', 71500.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        (SELECT position_id FROM positions WHERE name = 'station_administrator'),
        'Оксана', 'Яровая', 'Валерьевна', '1984-05-22', '+7 (000) 734-80-16', 'o.yarovaya@example.org',
        '2024-08-19', 83750.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Ксения', 'Зорина', 'Ильинична', '2000-06-14', '+7 (000) 593-16-48', NULL, '2026-01-22', 56500.00,
        true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Егор', 'Вересов', 'Антонович', '2001-11-02', '+7 (000) 416-25-38', 'e.veresov@example.com',
        '2025-09-10', 56000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT position_id FROM positions WHERE name = 'mechanic'),
        'Станислав', 'Рябинин', 'Ильич', '1987-07-09', '+7 (000) 865-49-33', 's.ryabinin@example.org',
        '2023-10-12', 73000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        (SELECT position_id FROM positions WHERE name = 'station_administrator'),
        'Наталья', 'Осипова', 'Андреевна', '1985-08-21', '+7 (000) 520-37-49', NULL, '2024-04-04', 84500.00,
        true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Алёна', 'Рощина', 'Михайловна', '2002-03-18', '+7 (000) 946-17-62', 'a.roshchina@example.org',
        '2026-04-03', 58000.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT position_id FROM positions WHERE name = 'rental_assistant'),
        'Глеб', 'Лукин', 'Олегович', '1999-10-31', '+7 (000) 665-29-85', NULL, '2025-05-06', 56500.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT position_id FROM positions WHERE name = 'mechanic'),
        'Матвей', 'Каменев', 'Львович', '1991-04-27', '+7 (000) 148-62-73', 'm.kamenev@example.com',
        '2024-09-02', 69500.00, true
    ),
    (
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        (SELECT position_id FROM positions WHERE name = 'station_administrator'),
        'Юлия', 'Зимина', 'Анатольевна', '1988-01-05', '+7 (000) 813-40-26', 'y.zimina@example.com',
        '2025-03-18', 82500.00, true
    ),
    (
        NULL,
        (SELECT position_id FROM positions WHERE name = 'network_manager'),
        'Алексей', 'Горский', 'Фёдорович', '1979-02-06', '+7 (000) 291-58-47', 'a.gorsky@example.org',
        '2023-01-13', 132500.00, true
    ),
    (
        NULL,
        (SELECT position_id FROM positions WHERE name = 'technical_support_specialist'),
        'Татьяна', 'Демидова', 'Сергеевна', '1996-11-30', '+7 (000) 731-28-13', 't.demidova@example.org',
        '2024-10-21', 72500.00, true
    ),
    (
        NULL,
        (SELECT position_id FROM positions WHERE name = 'technical_support_specialist'),
        'Николай', 'Ветров', NULL, '1994-06-11', '+7 (000) 692-50-47', 'n.vetrov@example.com', '2025-08-08',
        74750.00, true
    ),
    (
        NULL,
        (SELECT position_id FROM positions WHERE name = 'technical_support_specialist'),
        'Любовь', 'Широкова', 'Юрьевна', '1998-07-14', '+7 (000) 287-94-60', NULL, '2025-11-24', 71750.00,
        true
    );
SELECT * FROM employees;
COMMIT;


BEGIN;
INSERT INTO rentals (
    customer_id, bicycle_id, station_id, start, planned_end, actual_end, issued_by, accepted_by, status
)
VALUES
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 621-43-08'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N25K037148'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        '2026-12-02 10:00+03', '2026-12-02 12:00+03', '2026-12-02 11:58+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 240-61-32'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 842-37-15'),
        'completed'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 818-27-53'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'CT3X25M01962'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        '2026-12-14 14:00+03', '2026-12-14 16:00+03', '2026-12-14 15:57+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 842-37-15'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 240-61-32'),
        'completed'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 273-60-45'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'MT8P25A05681'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        '2026-12-08 11:00+03', '2026-12-08 12:00+03', '2026-12-08 14:00+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 240-61-32'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 240-61-32'),
        'completed'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 910-38-16'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N24D061768'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        '2026-12-03 10:15+03', '2026-12-03 12:15+03', '2026-12-03 12:06+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 732-19-60'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 910-46-23'),
        'completed'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 346-75-29'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N25K037268'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-53'),
        '2026-12-04 09:00+03', '2026-12-05 09:00+03', '2026-12-05 08:57+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 167-52-96'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 820-34-72'),
        'completed'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 580-13-86'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'TR29M25A06472'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        '2026-12-14 16:15+03', '2026-12-14 20:15+03', NULL,
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 842-37-15'),
        NULL, 'active'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 743-05-62'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'TX3B24H01836'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        '2026-12-15 11:00+03', '2026-12-15 13:00+03', NULL, NULL, NULL, 'booked'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 439-21-76'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'TR29M25A06637'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-52'),
        '2026-12-16 12:00+03', '2026-12-16 15:00+03', NULL, NULL, NULL, 'booked'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 202-96-31'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'TX3B24H01836'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        '2026-12-13 09:30+03', '2026-12-13 10:30+03', NULL, NULL, NULL, 'cancelled'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 695-18-04'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N24D062005'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-54'),
        '2026-12-09 12:00+03', '2026-12-09 13:00+03', '2026-12-09 12:56+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 593-16-48'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 416-25-38'),
        'completed'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 328-74-90'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N25K037514'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-55'),
        '2026-12-17 08:00+03', '2026-12-17 10:00+03', NULL, NULL, NULL, 'booked'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 874-33-52'),
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N25K037148'),
        (SELECT station_id FROM stations WHERE phone = '+7 (000) 201-14-51'),
        '2026-12-02 12:10+03', '2026-12-02 14:10+03', '2026-12-02 14:06+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 842-37-15'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 240-61-32'),
        'completed'
    );
SELECT * FROM rentals;
COMMIT;


BEGIN;
INSERT INTO service_jobs (bicycle_id, employee_id, job_type, started_at, finished_at, status)
VALUES
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N25K037148'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 609-84-51'),
        'inspection', '2026-12-02 11:59+03', '2026-12-02 12:07+03', 'completed'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'CT3X25M01962'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 609-84-51'),
        'inspection', '2026-12-14 16:00+03', NULL, 'in_progress'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'MT8P25A05681'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 609-84-51'),
        'inspection', '2026-12-08 14:06+03', '2026-12-08 14:25+03', 'completed'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N24D061768'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 394-60-87'),
        'inspection', '2026-12-03 12:10+03', '2026-12-03 12:21+03', 'completed'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N25K037268'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 283-64-57'),
        'inspection', '2026-12-05 09:00+03', '2026-12-05 09:15+03', 'completed'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N24D062005'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 865-49-33'),
        'inspection', '2026-12-09 12:57+03', '2026-12-09 13:10+03', 'completed'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'MT8P25A05681'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 609-84-51'),
        'repair', NULL, NULL, 'pending'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'TR27S19H02418'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 609-84-51'),
        'scheduled_maintenance', '2026-12-06 09:30+03', '2026-12-06 10:30+03', 'completed'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'CT3R24D01683'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 394-60-87'),
        'scheduled_maintenance', '2026-12-14 17:05+03', NULL, 'in_progress'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'C7N25K037148'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 609-84-51'),
        'inspection', '2026-12-02 14:07+03', '2026-12-02 14:15+03', 'completed'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'CT3R24D01772'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 865-49-33'),
        'repair', '2026-12-11 13:20+03', NULL, 'in_progress'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'TX3R25B02976'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 148-62-73'),
        'scheduled_maintenance', '2026-12-10 08:20+03', '2026-12-10 09:05+03', 'completed'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'MT8K26D08769'),
        NULL, 'scheduled_maintenance', NULL, NULL, 'pending'
    );
SELECT * FROM service_jobs;
COMMIT;


BEGIN;
INSERT INTO damage_cases (service_job_id, description, cause, responsibility, status)
VALUES
    (
        (SELECT j.service_job_id
         FROM service_jobs AS j JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'MT8P25A05681' AND j.started_at = '2026-12-08 14:06+03'),
        'Треснул корпус правой манетки', 'Велосипед упал на правый бок во время проката', 'customer',
        'approved'
    ),
    (
        (SELECT j.service_job_id
         FROM service_jobs AS j JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'MT8P25A05681' AND j.started_at = '2026-12-08 14:06+03'),
        'Износ задних тормозных колодок', 'Длительная эксплуатация', 'company', 'approved'
    ),
    (
        (SELECT j.service_job_id
         FROM service_jobs AS j JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N24D061768' AND j.started_at = '2026-12-03 12:10+03'),
        'След на защитной накладке рамы', 'Потёртость на сменной накладке', 'company', 'rejected'
    ),
    (
        (SELECT j.service_job_id
         FROM service_jobs AS j JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'TR27S19H02418' AND j.started_at = '2026-12-06 09:30+03'),
        'Трещина правого пера рамы', 'Усталость металла возле сварного шва', 'company', 'approved'
    ),
    (
        (SELECT j.service_job_id
         FROM service_jobs AS j JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'CT3X25M01962' AND j.started_at = '2026-12-14 16:00+03'),
        'Обнаружен люфт левой педали', NULL, NULL, 'pending'
    ),
    (
        (SELECT j.service_job_id
         FROM service_jobs AS j JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N24D062005' AND j.started_at = '2026-12-09 12:57+03'),
        'Погнут задний багажник', 'Удар при перевозке велосипеда клиентом', 'customer', 'approved'
    ),
    (
        (SELECT j.service_job_id
         FROM service_jobs AS j JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N25K037268' AND j.started_at = '2026-12-05 09:00+03'),
        'Повреждена рукоятка тормозной ручки', 'Контакт с бордюром во время проката', 'customer', 'approved'
    ),
    (
        (SELECT j.service_job_id
         FROM service_jobs AS j JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'TX3R25B02976' AND j.started_at = '2026-12-10 08:20+03'),
        'Цепь растянулась сверх допуска', 'Естественный износ', 'company', 'approved'
    );
SELECT * FROM damage_cases;
COMMIT;


BEGIN;
INSERT INTO write_off_requests (
    bicycle_id, requested_by, reason, requested_at, decided_by, decided_at, decision_note, status
)
VALUES
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'TR27S19H02418'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 609-84-51'),
        'Трещина в несущей части рамы; производитель раму на замену не поставляет.', '2026-12-06 10:45+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 495-27-68'),
        '2026-12-06 13:10+03', 'Списание одобрено по заключению механика.', 'approved'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'CT3R24D01772'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 865-49-33'),
        'Выявлена деформация рулевого стакана; требуется оценка восстановления.', '2026-12-12 11:15+03', NULL,
        NULL, NULL, 'pending'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'FR29N23B06819'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 394-60-87'),
        'Предложено списание из-за повреждения задней втулки.', '2026-11-27 12:10+03',
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 651-83-24'),
        '2026-11-27 16:35+03', 'Подтверждена возможность замены втулки.', 'rejected'
    ),
    (
        (SELECT bicycle_id FROM bicycles WHERE serial_number = 'MT8K26D08867'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 148-62-73'),
        'Не удалось запустить контроллер освещения.', '2026-11-29 08:40+03', NULL, NULL,
        'Механик отозвал заявку после замены провода.', 'cancelled'
    );
SELECT * FROM write_off_requests;
COMMIT;


BEGIN;
INSERT INTO payments (rental_id, tariff_id, type, method, cost, status, paid_at)
VALUES
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N25K037148' AND r.start = '2026-12-02 10:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'City 7' AND t.status = 'active'),
        'rental_fee', 'bank_card', 600.00, 'paid', '2026-12-02 09:55+03'
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'CT3X25M01962' AND r.start = '2026-12-14 14:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'City 3' AND t.status = 'active'),
        'rental_fee', 'qr_code', 520.00, 'paid', '2026-12-14 13:54+03'
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'MT8P25A05681' AND r.start = '2026-12-08 11:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'Metro 8' AND t.status = 'active'),
        'rental_fee', 'cash', 320.00, 'paid', '2026-12-08 10:54+03'
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'MT8P25A05681' AND r.start = '2026-12-08 11:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'Metro 8' AND t.status = 'active'),
        'late_return_penalty', NULL, 1280.00, 'overdue', NULL
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N24D061768' AND r.start = '2026-12-03 10:15+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'City 7' AND t.status = 'active'),
        'rental_fee', 'qr_code', 600.00, 'paid', '2026-12-03 10:09+03'
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N25K037268' AND r.start = '2026-12-04 09:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'City 7' AND t.status = 'active'),
        'rental_fee', 'bank_transfer', 1400.00, 'paid', '2026-12-03 18:20+03'
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'TR29M25A06472' AND r.start = '2026-12-14 16:15+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'Trail 29' AND t.status = 'active'),
        'rental_fee', 'bank_card', 1800.00, 'paid', '2026-12-14 16:08+03'
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'TX3B24H01836' AND r.start = '2026-12-15 11:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'Touring 3' AND t.status = 'active'),
        'rental_fee', NULL, 800.00, 'awaiting_payment', NULL
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'TR29M25A06637' AND r.start = '2026-12-16 12:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'Trail 29' AND t.status = 'active'),
        'rental_fee', 'bank_card', 1350.00, 'paid', '2026-12-13 19:28+03'
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N24D062005' AND r.start = '2026-12-09 12:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'City 7' AND t.status = 'active'),
        'rental_fee', 'cash', 300.00, 'paid', '2026-12-09 11:55+03'
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N25K037514' AND r.start = '2026-12-17 08:00+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'City 7' AND t.status = 'active'),
        'rental_fee', NULL, 600.00, 'awaiting_payment', NULL
    ),
    (
        (SELECT r.rental_id
         FROM rentals AS r JOIN bicycles AS b USING (bicycle_id)
         WHERE b.serial_number = 'C7N25K037148' AND r.start = '2026-12-02 12:10+03'),
        (SELECT t.tariff_id
         FROM tariffs AS t JOIN bicycle_types AS bt USING (bicycle_type_id)
         WHERE bt.model = 'City 7' AND t.status = 'active'),
        'rental_fee', 'qr_code', 600.00, 'paid', '2026-12-02 12:08+03'
    );
SELECT * FROM payments;
COMMIT;


BEGIN;
INSERT INTO damage_payments (damage_case_id, method, cost, status, paid_at)
VALUES
    (
        (SELECT damage_case_id FROM damage_cases WHERE description = 'Треснул корпус правой манетки'),
        'bank_card', 1850.00, 'paid', '2026-12-10 16:42+03'
    ),
    (
        (SELECT damage_case_id FROM damage_cases WHERE description = 'Погнут задний багажник'),
        NULL, 1450.00, 'overdue', NULL
    ),
    (
        (SELECT damage_case_id FROM damage_cases WHERE description = 'Повреждена рукоятка тормозной ручки'),
        NULL, 940.00, 'awaiting_payment', NULL
    );
SELECT * FROM damage_payments;
COMMIT;


BEGIN;
INSERT INTO requests (sent_by_customer_id, sent_by_employee_id, received_by, text, status, response)
VALUES
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 621-43-08'),
        NULL,
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 731-28-13'),
        'В личном кабинете не открывается чек за прокат.', 'approved',
        'Восстановили ссылку на чек в истории прокатов.'
    ),
    (
        NULL,
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 732-19-60'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 692-50-47'),
        'После смены принтера пропала печать квитанций на Набережной.', 'approved',
        'Обновили настройки принтера на рабочем месте.'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 439-21-76'),
        NULL,
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 287-94-60'),
        'Можно ли указать отдельный адрес почты для квитанций?', 'pending', NULL
    ),
    (
        NULL,
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 520-37-49'),
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 731-28-13'),
        'Карточка пункта на Озёрной показывает прежнее расписание.', 'pending', NULL
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 695-18-04'),
        NULL,
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 692-50-47'),
        'Прошу изменить время возврата в истории прокатов.', 'rejected',
        'Проверили запись выдачи и возврата; время соответствует журналу.'
    ),
    (
        NULL,
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 665-29-85'),
        NULL, 'Не открывается список велосипедов пункта на Вокзальной.', 'cancelled',
        'Список открылся после повторного входа.'
    ),
    (
        (SELECT customer_id FROM customers WHERE phone = '+7 (000) 818-27-53'),
        NULL,
        (SELECT employee_id FROM employees WHERE phone = '+7 (000) 287-94-60'),
        'Не отображается подтверждение оплаты картой за 14 декабря.', 'pending', NULL
    );
SELECT * FROM requests;
COMMIT;
