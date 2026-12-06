# icbank

A money-transfer backend I'm building in Java and Spring Boot to learn how banking systems keep money correct.

The main idea: the database should refuse bad data on its own. If my Java code has a bug, Postgres should still stop a negative balance or a duplicate transfer.

> Work in progress. The schema and migrations are done. Next up: JPA repositories and the transfer service.

## Stack

- Java 25, Spring Boot 4.1 (Web MVC, Data JPA)
- Hibernate 7, with `ddl-auto=validate` so it never touches the schema
- PostgreSQL 18
- Flyway for migrations
- Gradle

## How it works

**Constraints in the database.** Balances can't go below zero, amounts must be positive, and you can't transfer to the same account. These are `CHECK`, `UNIQUE` and foreign-key constraints, not just `if` statements in the service layer.

**Double-entry ledger.** Each transfer writes one `DEBIT` and one `CREDIT` row to `ledger_entries`. A unique constraint on `(transfer_id, direction)` means there can't be two of either, so debits should always equal credits.

**Idempotency keys.** A client can send an idempotency key with a transfer. It's `UNIQUE`, so if the same request is retried, the second insert fails instead of moving money twice.

**Nothing gets edited.** Ledger entries and audit logs are append-only. To fix a mistake you add a new entry.

## Tables

| Table | What it stores | Rules |
|---|---|---|
| `customers` | Bank customers | unique email |
| `accounts` | Customer accounts | unique account number, `balance >= 0` |
| `transactions` | Deposits and withdrawals | `amount > 0`, type is `DEPOSIT` or `WITHDRAWAL` |
| `transfers` | Account-to-account transfers | `amount > 0`, sender ≠ receiver, unique idempotency key |
| `ledger_entries` | Debit/credit rows per transfer | one `DEBIT` and one `CREDIT` per transfer |
| `account_limits` | Daily transfer limit | one per account, `limit > 0` |
| `beneficiaries` | Saved recipients | no duplicate account or nickname per customer |
| `audit_logs` | Security events | outcome is `SUCCESS` or `FAILURE`, details in JSONB |

`audit_logs` has no foreign keys on purpose. It needs to log failed actions and keep records even after the related rows are gone.

## Migrations

All in `src/main/resources/db/migration`:

- `V1` customers, accounts, transactions, transfers, ledger entries
- `V2` daily transfer limits + index on `(from_account_id, created_at)`
- `V3` beneficiaries
- `V4` audit logs

## Running it

You need JDK 25 and PostgreSQL 18.

```bash
createdb -U postgres icbank
export DB_PASSWORD=your_password
./gradlew bootRun
```

Flyway runs the migrations on startup, then Hibernate checks the entities match the tables.

## To do

- [x] Schema with constraints and indexes
- [x] Flyway migrations
- [ ] JPA repositories
- [ ] `@Transactional` transfer service (transfer, ledger rows, balances and audit log in one transaction)
- [ ] Daily limit checks
- [ ] REST API and error handling
- [ ] Integration tests with Testcontainers
