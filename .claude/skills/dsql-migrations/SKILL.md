---
name: dsql-migrations
description: Rules for database models, queries and Alembic migrations that must stay compatible with Amazon Aurora DSQL. Use whenever you add or change tables, columns, indexes, migrations or transactional code.
---

# Aurora DSQL compatibility

Locally we run Postgres; in AWS we run Aurora DSQL (ADR-03). Write code so the same code works in both.

## Schema

- Primary keys are `UUID`, generated in the app (`uuid.uuid4()`), not `SERIAL` and not sequences.
- **No foreign keys** (`FOREIGN KEY`). A relationship is just a `*_id UUID` column. The repository layer checks that the related record exists.
- No triggers, no extensions (`CREATE EXTENSION`), no temporary tables.
- Time as `TIMESTAMPTZ` in UTC.
- Indexes are created in a separate migration.

## Alembic migrations

- **One DDL statement per migration** (one `create_table`, one `add_column`, one `create_index`).
- DDL and data changes go into separate migrations.
- Every migration has a working `downgrade`.
- The file name describes the action: `create_items_table`, `add_currency_to_items`.

## Transactions

- DSQL uses optimistic concurrency: on a conflict the transaction fails and must be retried.
- Writes that can conflict (reservations, pledges, accepting invitations) go through a retry helper: up to 3 attempts with a short pause.
- Reservations have a test: of two concurrent requests, only one gets the reservation and the other gets a clear error.

## Before committing

- [ ] No `ForeignKey(...)` in SQLAlchemy models.
- [ ] New keys are UUIDs.
- [ ] One DDL statement per migration, with a `downgrade`.
- [ ] Relationship checks live in the repository, with a test for a non-existent ID.
