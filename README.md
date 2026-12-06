# icbank

A banking and money-transfer backend built with Java and Spring Boot, focused on **data integrity**: every rule that protects money is enforced by the database itself, not only by application code.

> **Status:** in active development. The database schema and migrations are complete; the JPA repository layer and the transactional transfer service are being built next.

## Tech stack

| Layer | Technology |
|---|---|
| Language | Java 25 |
| Framework | Spring Boot 4.1 (Spring Web MVC, Spring Data JPA) |
| ORM | Hibernate 7 (`ddl-auto=validate`, never generates schema) |
| Database | PostgreSQL 18 |
| Migrations | Flyway |
| Build | Gradle |

## Design principles

- **The database is the last line of defence.** Balances can't go negative, transfers can't go to the same account, and amounts must be positive, enforced with `CHECK`, `UNIQUE` and foreign-key constraints, whatever code writes the row.
- **Double-entry ledger.** Every transfer is recorded as one `DEBIT` and one `CREDIT` entry. A composite unique constraint guarantees at most one of each per transfer, so the books can be audited by checking that debits equal credits.
- **Idempotent transfers.** Each transfer can carry a client-generated idempotency key under a `UNIQUE` constraint, so a retried request can never move money twice.
- **Schema as code.** All schema changes are versioned Flyway migrations in `src/main/resources/db/migration`. Hibernate only validates entities against the schema; it never modifies it.
- **Append-only history.** Ledger entries and audit logs are never edited. Corrections are made by adding new entries.

## Data model

```mermaid
erDiagram
    customers ||--o{ accounts : owns
    customers ||--o{ beneficiaries : saves
    accounts ||--o{ transactions : has
    accounts ||--o{ transfers : sends
    accounts ||--o{ transfers : receives
    accounts ||--o{ ledger_entries : "is posted to"
    accounts ||--o| account_limits : "is limited by"
    accounts ||--o{ beneficiaries : "is saved as"
    transfers ||--|{ ledger_entries : "is recorded as"
```

`audit_logs` is intentionally not linked by foreign keys, so it can record failed actions and outlive the rows it describes.

| Table | Purpose | Key constraints |
|---|---|---|
| `customers` | Bank customers | unique email |
| `accounts` | Customer accounts | unique account number, `balance >= 0` |
| `transactions` | Deposits and withdrawals | `amount > 0`, type in (`DEPOSIT`, `WITHDRAWAL`) |
| `transfers` | Account-to-account transfers | `amount > 0`, sender ≠ receiver, unique idempotency key |
| `ledger_entries` | Double-entry records for each transfer | one `DEBIT` and one `CREDIT` per transfer |
| `account_limits` | Daily transfer limit per account | one limit per account, limit `> 0` |
| `beneficiaries` | Saved recipients per customer | no duplicate account or nickname per customer, non-blank nickname |
| `audit_logs` | Security audit trail | outcome in (`SUCCESS`, `FAILURE`), JSONB details |

## Migrations

| Version | Description |
|---|---|
| V1 | Baseline schema: customers, accounts, transactions, transfers, ledger entries |
| V2 | Daily transfer limits and a composite `(from_account_id, created_at)` index |
| V3 | Saved beneficiaries |
| V4 | Security audit logs |

## Running locally

**Requirements:** JDK 25, PostgreSQL 18.

1. Create the database:
   ```bash
   createdb -U postgres icbank
   ```
2. Set the database password as an environment variable (it is never stored in the repository):
   ```bash
   export DB_PASSWORD=your_password
   ```
3. Start the application:
   ```bash
   ./gradlew bootRun
   ```

On startup, Flyway applies any pending migrations, then Hibernate validates the entities against the schema.

## Roadmap

- [x] Schema with integrity constraints and indexes
- [x] Versioned migrations with Flyway
- [ ] JPA repositories
- [ ] `@Transactional` transfer service (transfer + ledger + balances + audit log, all-or-nothing)
- [ ] Daily limit enforcement
- [ ] REST API and error handling
- [ ] Integration tests with Testcontainers

## Author

Ian Chrispin Waweru · [GitHub](https://github.com/ianchrispin43-hash)
