-- 1. Справочник валют
CREATE TABLE currency (
                          id BIGSERIAL PRIMARY KEY,
                          code   VARCHAR(3)      PRIMARY KEY,
                          scale  INTEGER      NOT NULL CHECK (scale >= 0),
                          symbol VARCHAR(10)  NOT NULL,
                          name   VARCHAR(100) NOT NULL,
                          CONSTRAINT uq_currencies_code UNIQUE (code)
);

-- 1.1. Валюты data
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

-- 2. Пользователи и роли
CREATE TABLE app_user (
                          id            UUID         PRIMARY KEY,
                          email         VARCHAR(255) NOT NULL UNIQUE,
                          phone         VARCHAR(50)  UNIQUE,
                          password_hash VARCHAR(255) NOT NULL,
                          status        VARCHAR(20)  NOT NULL,
                          version       BIGINT       NOT NULL DEFAULT 0
);

CREATE TABLE user_role (
                           user_id UUID        NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
                           role    VARCHAR(30) NOT NULL,
                           PRIMARY KEY (user_id, role)
);

-- 3. Счета и проводки (Ledger)
CREATE TABLE account (
                         id       UUID           PRIMARY KEY,
                         user_id  UUID           NOT NULL REFERENCES app_user (id),
                         currency VARCHAR(3)     NOT NULL REFERENCES currency (code),
                         balance  NUMERIC(19, 8) NOT NULL DEFAULT 0 CHECK (balance >= 0),
                         version  BIGINT         NOT NULL DEFAULT 0,
                         CONSTRAINT uk_account_user_currency UNIQUE (user_id, currency)
);

CREATE INDEX idx_account_user_id ON account (user_id);

CREATE TABLE ledger_entry (
                              id            BIGSERIAL      PRIMARY KEY,
                              operation_id  UUID           NOT NULL,
                              account_id    UUID           NOT NULL REFERENCES account (id),
                              entry_type    VARCHAR(10)    NOT NULL,
                              amount        NUMERIC(19, 8) NOT NULL CHECK (amount > 0),
                              currency      CHAR(3)        NOT NULL REFERENCES currency (code),
                              balance_after NUMERIC(19, 8) NOT NULL CHECK (balance_after >= 0),
                              ref_type      VARCHAR(30)    NOT NULL,
                              ref_id        UUID           NOT NULL,
                              created_at    TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_ledger_account_created ON ledger_entry (account_id, created_at DESC);
CREATE INDEX idx_ledger_operation_id ON ledger_entry (operation_id);
CREATE INDEX idx_ledger_ref ON ledger_entry (ref_type, ref_id);

-- 4. Валютные операции (FX)
CREATE TABLE fx_rate (
                         id          UUID           PRIMARY KEY,
                         base        CHAR(3)        NOT NULL REFERENCES currency (code),
                         quote       CHAR(3)        NOT NULL REFERENCES currency (code),
                         rate        NUMERIC(19, 8) NOT NULL CHECK (rate > 0),
                         source      VARCHAR(50)    NOT NULL,
                         provider_ts TIMESTAMPTZ    NOT NULL,
                         fetched_at  TIMESTAMPTZ    NOT NULL,
                         CONSTRAINT uk_fx_rate_base_quote_fetched UNIQUE (base, quote, fetched_at)
);

CREATE INDEX idx_fx_rate_pair_latest ON fx_rate (base, quote, fetched_at DESC);

CREATE TABLE fx_quote (
                          id              UUID           PRIMARY KEY,
                          user_id         UUID           NOT NULL REFERENCES app_user (id),
                          from_account_id UUID           NOT NULL REFERENCES account (id),
                          to_account_id   UUID           NOT NULL REFERENCES account (id),
                          from_amount     NUMERIC(19, 8) NOT NULL CHECK (from_amount > 0),
                          to_amount       NUMERIC(19, 8) NOT NULL CHECK (to_amount > 0),
                          rate_id         UUID           NOT NULL REFERENCES fx_rate (id),
                          fee             NUMERIC(19, 8) NOT NULL DEFAULT 0 CHECK (fee >= 0),
                          expires_at      TIMESTAMPTZ    NOT NULL,
                          status          VARCHAR(20)    NOT NULL
);

CREATE INDEX idx_fx_quote_user_id ON fx_quote (user_id);
CREATE INDEX idx_fx_quote_status_expires ON fx_quote (status, expires_at);

CREATE TABLE fx_operation (
                              id          UUID        PRIMARY KEY,
                              quote_id    UUID        NOT NULL UNIQUE REFERENCES fx_quote (id),
                              status      VARCHAR(20) NOT NULL,
                              executed_at TIMESTAMPTZ,
                              version     BIGINT      NOT NULL DEFAULT 0
);

-- 5. Платежи, идемпотентность и аудит
CREATE TABLE payment (
                         id                  UUID           PRIMARY KEY,
                         user_id             UUID           NOT NULL REFERENCES app_user (id),
                         account_id          UUID           NOT NULL REFERENCES account (id),
                         provider            VARCHAR(50)    NOT NULL,
                         provider_payment_id VARCHAR(255)   NOT NULL UNIQUE,
                         amount              NUMERIC(19, 8) NOT NULL CHECK (amount > 0),
                         currency            CHAR(3)        NOT NULL REFERENCES currency (code),
                         status              VARCHAR(20)    NOT NULL,
                         payload             JSONB
);

CREATE INDEX idx_payment_user_id ON payment (user_id);
CREATE INDEX idx_payment_account_id ON payment (account_id);

CREATE TABLE idempotency_key (
                                 id              UUID         PRIMARY KEY,
                                 user_id         UUID         NOT NULL REFERENCES app_user (id),
                                 endpoint        VARCHAR(255) NOT NULL,
                                 key             VARCHAR(255) NOT NULL,
                                 request_hash    VARCHAR(255) NOT NULL,
                                 response_status INTEGER,
                                 response_body   JSONB,
                                 expires_at      TIMESTAMPTZ  NOT NULL,
                                 CONSTRAINT uk_idempotency_user_endpoint_key UNIQUE (user_id, endpoint, key)
);

CREATE INDEX idx_idempotency_expires_at ON idempotency_key (expires_at);

CREATE TABLE audit_log (
                           id             UUID         PRIMARY KEY,
                           actor_id       UUID,
                           action         VARCHAR(100) NOT NULL,
                           entity_type    VARCHAR(100) NOT NULL,
                           entity_id      VARCHAR(255) NOT NULL,
                           before_state   JSONB,
                           after_state    JSONB,
                           correlation_id VARCHAR(100),
                           ip             VARCHAR(45),
                           created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audit_entity ON audit_log (entity_type, entity_id);
CREATE INDEX idx_audit_actor_created ON audit_log (actor_id, created_at DESC);
CREATE INDEX idx_audit_correlation_id ON audit_log (correlation_id);

--changeset dev:002-ledger-append-only splitStatements:false
--comment: Enforce append-only rule on ledger_entry at database level
CREATE OR REPLACE FUNCTION prevent_ledger_modification()
    RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'ledger_entry is append-only: % operations are forbidden', TG_OP;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ledger_entry_immutable
    BEFORE UPDATE OR DELETE ON ledger_entry
    FOR EACH ROW EXECUTE FUNCTION prevent_ledger_modification();
