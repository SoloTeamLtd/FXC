-- SELECT * FROM currencies;
-- ALTER TABLE currency RENAME TO currencies;
-- ALTER TABLE currencies DROP CONSTRAINT currency_pkey;
-- ALTER TABLE currencies ADD COLUMN id BIGSERIAL PRIMARY KEY;
-- ALTER TABLE currencies ADD CONSTRAINT uq_currencies_code UNIQUE (code);

SELECT * FROM currencies;

-- 0. Валюты
CREATE TABLE currencies (
                          id BIGSERIAL PRIMARY KEY,
                          code VARCHAR(3) PRIMARY KEY,
                          name VARCHAR(100) NOT NULL,
                          symbol VARCHAR(10) NOT NULL,
                          scale INTEGER NOT NULL,
                          CONSTRAINT uq_currencies_code UNIQUE (code)
);

-- 0.1. Валюты data
INSERT INTO currencies (code, name, symbol, scale) VALUES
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

CREATE TABLE user_entities (
                          id UUID PRIMARY KEY,
                          email VARCHAR(255) NOT NULL UNIQUE,
                          phone VARCHAR(32) UNIQUE,
                          password_hash VARCHAR(255) NOT NULL,
                          status VARCHAR(32) NOT NULL,
                          version BIGINT NOT NULL DEFAULT 0
);

CREATE TABLE user_role (
                           user_id UUID NOT NULL REFERENCES user_entities(id) ON DELETE CASCADE,
                           role VARCHAR(32) NOT NULL,
                           PRIMARY KEY (user_id, role)
);





