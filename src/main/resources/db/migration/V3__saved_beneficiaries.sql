CREATE TABLE beneficiaries (
    id                     BIGINT GENERATED ALWAYS AS IDENTITY,
    customer_id            BIGINT      NOT NULL,
    beneficiary_account_id BIGINT      NOT NULL,
    nickname               VARCHAR(50) NOT NULL,
    created_at             TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT beneficiaries_pkey PRIMARY KEY (id),
    CONSTRAINT beneficiaries_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers (id),
    CONSTRAINT beneficiaries_account_id_fkey FOREIGN KEY (beneficiary_account_id) REFERENCES accounts (id),
    CONSTRAINT beneficiaries_nickname_check CHECK (length(trim(nickname)) > 0),
    CONSTRAINT uq_beneficiaries_customer_account UNIQUE (customer_id, beneficiary_account_id),
    CONSTRAINT uq_beneficiaries_customer_nickname UNIQUE (customer_id, nickname)
);