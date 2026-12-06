CREATE TABLE account_limits (
    account_id           BIGINT        NOT NULL,
    daily_transfer_limit NUMERIC(12,2) NOT NULL,
    updated_at           TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT account_limits_pkey PRIMARY KEY (account_id),
    CONSTRAINT account_limits_account_id_fkey FOREIGN KEY (account_id) REFERENCES accounts (id),
    CONSTRAINT account_limits_daily_limit_check CHECK (daily_transfer_limit > 0)
);

CREATE INDEX idx_transfers_from_account_created
    ON transfers (from_account_id, created_at);

DROP INDEX idx_transfers_from_account_id;