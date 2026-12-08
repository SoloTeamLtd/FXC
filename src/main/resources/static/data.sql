CREATE TABLE currency (
    code CHAR(3) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    scale INTEGER NOT NULL
);

INSERT INTO currency (code, name, symbol, scale) VALUES
                     ('USD', 'Доллар США', '$', 2),
                     ('EUR', 'Евро', '€', 2),
                     ('JPY', 'Японская иена', '¥', 0),
                     ('GBP', 'Фунт стерлингов', '£', 2),
                     ('CNY', 'Китайский юань', '¥', 2),
                     ('AUD', 'Австралийский доллар', 'A$', 2),
                     ('CAD', 'Канадский доллар', 'C$', 2),
                     ('CHF', 'Швейцарский франк', 'CHF', 2),
                     ('HKD', 'Гонконгский доллар', 'HK$', 2),
                     ('RUB', 'Российский рубль', '₽', 2);

INSERT INTO currency (code, name, symbol, scale) VALUES
                                                           ('KRW', 'Южнокорейская вона', '₩', 0),
                                                           ('VND', 'Вьетнамский донг', '₫', 0),
                                                           ('CLP', 'Чилийское песо', '$', 0),
                                                           ('KWD', 'Кувейтский динар', 'د.ك', 3),
                                                           ('BHD', 'Бахрейнский динар', '.د.ب', 3),
                                                           ('OMR', 'Оманский риал', 'ر.ع.', 3),
                                                           ('JOD', 'Иорданский динар', 'د.ا', 3),
                                                           ('TND', 'Тунисский динар', 'د.ت', 3),
                                                           ('CLF', 'Единица развития (Чили)', 'UF', 4),
                                                           ('UYW', 'Уругвайская условная единица', '$U', 4);

SELECT * FROM currency;

ALTER TABLE currency RENAME TO currencies;

-- ALTER TABLE currencies DROP CONSTRAINT currency_pkey;

ALTER TABLE currencies ADD COLUMN id BIGSERIAL PRIMARY KEY;

SELECT * FROM currencies;

ALTER TABLE currencies
    ADD CONSTRAINT uq_currencies_code UNIQUE (code);

-- 0. Валюты
CREATE TABLE currency (
                          id BIGSERIAL PRIMARY KEY,
                          code VARCHAR(3) PRIMARY KEY,
                          name VARCHAR(100) NOT NULL,
                          symbol VARCHAR(10) NOT NULL,
                          scale INTEGER NOT NULL,
                          CONSTRAINT uq_currencies_code UNIQUE (code)
);

-- 0.1. Валюты data
INSERT INTO currency (code, name, symbol, scale) VALUES
                     ('USD', 'Доллар США', '$', 2),
                     ('EUR', 'Евро', '€', 2),
                     ('JPY', 'Японская иена', '¥', 0),
                     ('GBP', 'Фунт стерлингов', '£', 2),
                     ('CNY', 'Китайский юань', '¥', 2),
                     ('AUD', 'Австралийский доллар', 'A$', 2),
                     ('CAD', 'Канадский доллар', 'C$', 2),
                     ('CHF', 'Швейцарский франк', 'CHF', 2),
                     ('HKD', 'Гонконгский доллар', 'HK$', 2),
                     ('RUB', 'Российский рубль', '₽', 2),
                     ('KRW', 'Южнокорейская вона', '₩', 0),
                     ('VND', 'Вьетнамский донг', '₫', 0),
                     ('CLP', 'Чилийское песо', '$', 0),
                     ('KWD', 'Кувейтский динар', 'د.ك', 3),
                     ('BHD', 'Бахрейнский динар', '.د.ب', 3),
                     ('OMR', 'Оманский риал', 'ر.ع.', 3),
                     ('JOD', 'Иорданский динар', 'د.ا', 3),
                     ('TND', 'Тунисский динар', 'د.ت', 3),
                     ('CLF', 'Единица развития (Чили)', 'UF', 4),
                     ('UYW', 'Уругвайская условная единица', '$U', 4);
