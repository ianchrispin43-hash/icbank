CREATE TABLE customers (
    id            BIGINT GENERATED ALWAYS AS IDENTITY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100) NOT NULL,
    phone_number  VARCHAR(15)  NOT NULL,
    date_of_birth DATE         NOT NULL,
    CONSTRAINT customers_pkey PRIMARY KEY (id),
    CONSTRAINT customers_email_key UNIQUE (email)
);

CREATE TABLE accounts (
    id             BIGINT GENERATED ALWAYS AS IDENTITY,
    customer_id    BIGINT        NOT NULL,
    account_number TEXT          NOT NULL,
    balance        NUMERIC(12,2) NOT NULL,
    CONSTRAINT accounts_pkey PRIMARY KEY (id),
    CONSTRAINT accounts_account_number_key UNIQUE (account_number),
    CONSTRAINT accounts_balance_check CHECK (balance >= 0),
    CONSTRAINT accounts_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers (id)
);
CREATE INDEX idx_accounts_customer_id ON accounts (customer_id);

CREATE TABLE transactions (
    id         BIGINT GENERATED ALWAYS AS IDENTITY,
    account_id BIGINT        NOT NULL,
    amount     NUMERIC(12,2) NOT NULL,
    type       TEXT          NOT NULL,
    created_at TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT transactions_pkey PRIMARY KEY (id),
    CONSTRAINT transactions_amount_check CHECK (amount > 0),
    CONSTRAINT transactions_type_check CHECK (type IN ('DEPOSIT', 'WITHDRAWAL')),
    CONSTRAINT transactions_account_id_fkey FOREIGN KEY (account_id) REFERENCES accounts (id)
);
CREATE INDEX idx_transactions_account_id ON transactions (account_id);

CREATE TABLE transfers (
    id              BIGINT GENERATED ALWAYS AS IDENTITY,
    from_account_id BIGINT        NOT NULL,
    to_account_id   BIGINT        NOT NULL,
    amount          NUMERIC(12,2) NOT NULL,
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    idempotency_key TEXT,
    CONSTRAINT transfers_pkey PRIMARY KEY (id),
    CONSTRAINT transfers_amount_check CHECK (amount > 0),
    CONSTRAINT chk_transfers_different_accounts CHECK (from_account_id <> to_account_id),
    CONSTRAINT uq_transfers_idempotency_key UNIQUE (idempotency_key),
    CONSTRAINT transfers_from_account_id_fkey FOREIGN KEY (from_account_id) REFERENCES accounts (id),
    CONSTRAINT transfers_to_account_id_fkey FOREIGN KEY (to_account_id) REFERENCES accounts (id)
);
CREATE INDEX idx_transfers_from_account_id ON transfers (from_account_id);
CREATE INDEX idx_transfers_to_account_id ON transfers (to_account_id);

CREATE TABLE ledger_entries (
    id          BIGINT GENERATED ALWAYS AS IDENTITY,
    transfer_id BIGINT        NOT NULL,
    account_id  BIGINT        NOT NULL,
    direction   TEXT          NOT NULL,
    amount      NUMERIC(12,2) NOT NULL,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ledger_entries_pkey PRIMARY KEY (id),
    CONSTRAINT ledger_entries_amount_check CHECK (amount > 0),
    CONSTRAINT ledger_entries_direction_check CHECK (direction IN ('DEBIT', 'CREDIT')),
    CONSTRAINT uq_ledger_transfer_direction UNIQUE (transfer_id, direction),
    CONSTRAINT ledger_entries_account_id_fkey FOREIGN KEY (account_id) REFERENCES accounts (id),
    CONSTRAINT ledger_entries_transfer_id_fkey FOREIGN KEY (transfer_id) REFERENCES transfers (id)
);
CREATE INDEX idx_ledger_entries_account_id ON ledger_entries (account_id);
