# Database Migration Strategy

## Purpose

Define ordering, compatibility, deployment, rollback, and governance rules for PostgreSQL schema migrations.

## Scope

This strategy applies independently to each service-owned PostgreSQL schema and to all future database changes derived from OpenSpec.

## Migration Ordering

Apply versioned migrations once, in ascending numeric order:

1. `001_initial_schema.sql` creates service schemas and owned business tables.
2. `002_indexes.sql` creates indexes for tables available after migration 001.
3. `003_constraints.sql` adds local foreign keys, checks, uniqueness, and History immutability.
4. `004_seed_reference_data.sql` records that no initial reference rows are required.
5. `005_outbox_inbox.sql` creates per-service idempotency, outbox, and inbox tables with their own constraints and indexes.

A migration ledger maintained by the selected migration tool records checksum, start/end time, outcome, and deployed version. A changed checksum for an already applied migration is a release failure; add a new migration instead of editing deployed history.

## Backward Compatibility

Database and service changes must support independent rolling deployment under NFR-023. During a compatibility window, the old and new service versions must both operate safely. New columns are nullable or have safe nonvolatile defaults until all writers populate them. Readers tolerate the expanded shape before new writers depend on it.

## Expand-and-Contract Approach

1. **Expand:** add compatible tables, columns, indexes, constraints in non-validating form where necessary, and dual-read/write capability.
2. **Migrate:** backfill in bounded, resumable batches; measure lag, errors, locks, and replication impact.
3. **Switch:** move reads to the new representation only after reconciliation proves equivalence.
4. **Contract:** remove obsolete structures only after every writer, reader, retained event, replay path, rollback version, and operational query no longer depends on them.

## Rollback Policy

Prefer forward correction. Application rollback must remain possible during the compatibility window without reversing durable business facts. A migration may have a tested reverse operation only when reversal cannot lose or reinterpret data. Data-destructive or semantically irreversible migrations have a restore/forward-repair runbook rather than a misleading down migration.

## Destructive Change Policy

Drops, narrowing type changes, status removal, column renames, irreversible transformations, and destructive retention changes require an OpenSpec impact review, backup/restore evidence, consumer/event replay analysis, and explicit approval. They occur only in the contract phase after observability proves the old representation unused.

## Zero-Downtime Considerations

- Keep transactions short and use explicit lock/statement timeouts selected for the environment.
- Avoid table rewrites on high-volume paths; stage defaults and validation.
- Add foreign keys and checks as `NOT VALID` in later production migrations when volume requires it, then validate separately.
- Do not hold application traffic on a migration lock.
- Preserve idempotency, outbox, inbox, History, and aggregate-version invariants throughout transition.

## Status Constraint Evolution

Canonical statuses use constrained `varchar`, not PostgreSQL enums. Add an OpenSpec-approved status by expanding the relevant current-table and History-table check constraints in a compatible migration before any writer emits it. Remove a status only after no row, retained event, replay, API client, or rollback version can reference it. Renaming a status is prohibited unless OpenSpec is changed first and the compatibility migration is explicitly designed.

## Production Index Creation

The initial empty-database baseline uses ordinary transactional index creation. On populated production tables, create large indexes with `CREATE INDEX CONCURRENTLY` in a migration that is not wrapped in a transaction, monitor progress and replication lag, and use `IF NOT EXISTS` only when the migration framework still verifies the expected definition. Validate that a new index is used before removing an older one.

## Data Backfill

Backfills are restartable, idempotent, bounded by primary-key or time windows, rate-limited, and observable. They preserve `created_at`, record an appropriate `updated_at`, increment `version` only when the aggregate is semantically changed, propagate Correlation ID where a business workflow exists, and never rewrite immutable History or OrderItem records. Reconciliation compares counts, hashes, nullability, and business invariants before cutover.

## Schema Versioning

Each service owns and versions migrations for its schema. A service deploys without requiring simultaneous database access by another service. Cross-service identifiers never become foreign keys. Contract/event compatibility and schema compatibility are reviewed together, but their deployments remain independently reversible within the compatibility window.

## Security and Execution Roles

Only a controlled migration role may execute DDL. Runtime service roles receive least-privilege access only to their owned schema. Read-only operational access is separately approved, audited, PII-filtered, and never used by another service as an integration mechanism. Credentials are supplied by managed secret storage and never appear in migrations.

## Related Documents

[Database design](../../docs/database-design.md), [schema report](../SCHEMA_REPORT.md), [database guidelines](../../.openspec/database-guidelines.md), [architecture](../../.openspec/architecture.md), [architecture decisions](../../.openspec/decisions.md), [security](../../.openspec/security.md).
