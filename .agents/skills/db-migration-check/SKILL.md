---
name: db-migration-check
description: Verify SQL / ORM database migrations for zero-downtime safety, lock risk, rollback plan, and index coverage before opening a PR.
---

# Database Migration Check Skill

Use this skill whenever a task adds or modifies files under `migrations/`, `prisma/migrations/`, or `db/`.

## Workflow

1. **Locate all changed migration files** via `git diff --name-only`.
2. **Check lock & downtime risk**:
   - Adding a `NOT NULL` column to an existing table without a `DEFAULT` (or two-step backfill) -> **BLOCK**.
   - `CREATE INDEX` without `CONCURRENTLY` on large PostgreSQL tables -> **WARN**.
   - Destructive `DROP TABLE` / `DROP COLUMN` / `ALTER COLUMN TYPE` in the same release as code still reading the old schema -> **BLOCK**.
3. **Check query & index alignment**:
   - Every new foreign key or high-frequency `WHERE` / `ORDER BY` filter has an index.
   - Uniqueness invariants enforced at the DB level (`UNIQUE` constraint), not only in app code.
4. **Verify locally**:
   - Run the migration up on a fresh database.
   - Run the test suite against the migrated schema.
   - Document the rollback path if the deploy fails mid-rollout.

## Output

Return a short verdict (`SAFE` or `BLOCKED`) with exact file paths, lock/data-loss risks, and required changes.
