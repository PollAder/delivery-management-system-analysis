# Database Guidelines

## Purpose
Define future persistence principles without providing SQL or physical schemas.

## Scope
Ownership, transactions, indexing, naming, deletion, and timestamps.

## Assumptions
- PostgreSQL is selected by ADR-004.
- Physical designs will be derived in roadmap Phase 4.

## Guidelines
- Each service exclusively owns its database/schema and persistence model. Cross-service reads use APIs or events; cross-database joins and writes are forbidden.
- A transaction is local to one service and aggregate consistency boundary. Use an outbox or equivalent for reliable event publication; distributed transactions are forbidden.
- Index primary identifiers, unique business/idempotency keys, foreign references within the same service, status/time operational queries, and outbox/consumer checkpoints. Validate indexes against measured query plans; avoid redundant and low-selectivity indexes.
- Use lowercase `snake_case` table and column names; plural table names; `_id` identifier suffixes; `_at` UTC instant suffixes; `_date` calendar dates; `is_` boolean prefixes.
- Soft deletion is allowed only when restoration or audit requires it and must use explicit `deleted_at` plus default query exclusion. Immutable audit/history data is retained, not soft-deleted. PII anonymization is distinct from deletion.
- Every mutable record has `created_at`, `updated_at`, and an optimistic concurrency version where competing writes are possible. Store UTC instants and preserve provider occurrence time separately from receipt time.

## Integrity, Scale, and Operations
- Enforce service-local uniqueness and referential integrity for aggregate invariants, including idempotency identities and one active logical record where the physical design supports it. Cross-service referential integrity is validated through trusted events/APIs and reconciliation, never database constraints.
- Choose partitioning only from measured volume, retention, and query needs. A partition key must not create a hot partition or make required uniqueness unenforceable; partition creation and retirement are automated before use.
- Define growth forecasts, storage headroom, connection budgets, query timeouts, lock timeouts, and maintenance behavior per service. Applications use bounded pools; adding service instances must not exhaust database connections.
- Schema migrations are versioned, forward-compatible during rolling deployment, observable, and reversible or paired with a tested recovery. Destructive contraction occurs only after all readers/writers and retained events no longer require the old shape.
- Backups, replicas, caches, search stores, and analytical projections do not become sources of truth. Restoration includes outbox/inbox/checkpoint consistency and post-restore reconciliation.
- Retention/anonymization operates in bounded batches, preserves required History evidence, and covers soft-deleted records, replicas, backups under expiry policy, caches, and projections.

## Related Documents
[architecture.md](architecture.md), [security.md](security.md), [coding-conventions.md](coding-conventions.md), [decisions.md](decisions.md).
