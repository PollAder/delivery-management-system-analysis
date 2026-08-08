# PostgreSQL Schema Report

## Executive Summary

The database baseline defines eight exclusively owned PostgreSQL 16+ service schemas and represents every canonical persistent entity or its explicitly documented operational equivalent. The design contains 42 tables, including per-service idempotency, transactional outbox, and consumer inbox structures. All 18 business and operational tables plus 24 cross-cutting tables have UUID primary keys. Foreign keys remain within the owning schema, canonical statuses exactly match the six OpenSpec status models, money uses `numeric(14,2)`, and mutable aggregates use positive optimistic-lock versions.

The migrations are ordered, transactionally bounded where PostgreSQL permits, free of duplicate table, index, and constraint names, and contain no credentials or demo business data. Static PostgreSQL-oriented syntax and structural validation passed. Execution against a live PostgreSQL 16 server remains a release-pipeline validation item because no PostgreSQL client/server or running container engine was available in the review environment.

## Quantitative Summary

| Measure | Count | Notes |
|---|---:|---|
| Target PostgreSQL version | 16+ | Uses PostgreSQL schemas, `jsonb`, partial indexes, arrays, `num_nonnulls`, and PL/pgSQL triggers |
| Service schemas | 8 | One per OpenSpec microservice |
| Tables | 42 | 18 business/operational plus 24 cross-cutting |
| Indexes | 114 | Explicit `CREATE INDEX` definitions; excludes implicit primary-key and unique-constraint indexes |
| Constraints | 324 | 282 explicitly named constraints plus 42 inline primary keys |
| Canonical status models | 6 | Order, Payment, warehouse preparation, Delivery, Courier, Assignment |
| PostgreSQL enum types | 0 | Constrained `varchar` is used consistently |
| Status reference tables/seed rows | 0 | No shared status tables; migration 004 is intentionally executable but empty |
| Outbox tables | 8 | One local outbox per service schema |
| Inbox tables | 8 | One local inbox per service schema |
| Status History tables | 6 | One for each aggregate/status model requiring transitions |
| Idempotency tables | 8 | One local command-idempotency table per service schema |

Five of the 114 explicit indexes are partial unique indexes that enforce conditional exclusivity for provider reference, active Courier reservations, and active Assignments. The constraint count excludes these indexes to avoid classifying index objects as table constraints.

## Service Ownership Matrix

| Schema | Owning service | Owned tables excluding cross-cutting tables | Local cross-cutting tables |
|---|---|---|---|
| `order_service` | Order Service | `customers`, `addresses`, `orders`, `order_items`, `order_history` | `idempotency_records`, `outbox_events`, `inbox_events` |
| `payment_service` | Payment Service | `payments`, `payment_history` | `idempotency_records`, `outbox_events`, `inbox_events` |
| `warehouse_service` | Warehouse Service | `preparations`, `preparation_history` | `idempotency_records`, `outbox_events`, `inbox_events` |
| `delivery_service` | Delivery Service | `deliveries`, `delivery_history` | `idempotency_records`, `outbox_events`, `inbox_events` |
| `courier_service` | Courier Service | `couriers`, `courier_reservations`, `courier_history` | `idempotency_records`, `outbox_events`, `inbox_events` |
| `assignment_service` | Assignment Service | `assignments`, `assignment_history` | `idempotency_records`, `outbox_events`, `inbox_events` |
| `notification_adapter_service` | Notification Adapter Service | `notification_attempts` | `idempotency_records`, `outbox_events`, `inbox_events` |
| `map_adapter_service` | Map Adapter Service | `map_lookups` | `idempotency_records`, `outbox_events`, `inbox_events` |

No shared business table or cross-service foreign key exists. Cross-service UUIDs are intentionally stored as references whose validity is enforced through service contracts, consumed facts, local invariants, and reconciliation.

## Entity Coverage

| OpenSpec model | Persistence representation | Result |
|---|---|---|
| Customer | `order_service.customers` | Covered |
| Address | `order_service.addresses`; immutable Order address snapshot in `orders.address_snapshot` | Covered |
| Order | `order_service.orders` | Covered |
| OrderItem | `order_service.order_items` with immutable mutation trigger | Covered |
| Payment | `payment_service.payments` | Covered |
| Delivery | `delivery_service.deliveries` | Covered |
| Courier | `courier_service.couriers` | Covered |
| Assignment | `assignment_service.assignments` | Covered |
| History | Six service-local immutable History tables | Covered according to subject ownership |
| Warehouse preparation state | `warehouse_service.preparations` | Covered as intentionally non-core operational state |
| Notification attempts | `notification_adapter_service.notification_attempts` | Covered as adapter operational records |
| Cached map results | `map_adapter_service.map_lookups` | Covered as adapter operational records |

## Status Consistency Results

All persisted canonical status sets match OpenSpec, OpenAPI, and AsyncAPI terminology:

- Order: 12 statuses.
- Payment: 6 statuses.
- Warehouse preparation: 5 statuses.
- Delivery: 11 statuses.
- Courier: 5 statuses.
- Assignment: 7 statuses.

The same sets constrain both aggregate rows and their previous/new History values. `validation_status` on Address is validation state, while idempotency, outbox, and inbox processing states are explicitly technical persistence states; none is represented as a new business status. Row checks protect status-dependent evidence and terminal timestamps. Ordered transition legality is intentionally enforced by owning-service transaction logic and audited through immutable History, because a row-level constraint cannot evaluate the prior committed state safely.

## OpenAPI Consistency Results

| Check | Result |
|---|---|
| Entity and service names | Pass |
| UUID identifiers | Pass |
| Canonical status spellings | Pass |
| Monetary amount and currency | Pass; `numeric(14,2)` and uppercase three-character currency |
| Correlation ID and Request ID persistence | Pass where operationally applicable |
| Idempotency behavior | Pass; scoped key, request hash, original response, expiry, processing state |
| Concurrency preconditions | Pass; mutable aggregates have positive `version` for conditional updates |
| API/database exposure boundary | Pass; internal audit, provider, and messaging columns are not asserted as public fields |

Database nullability permits lifecycle fields only before the corresponding business state requires them. Status-dependent checks require authorization, failure, cancellation, pickup, handoff, confirmation, and completion evidence at the appropriate persisted state.

## AsyncAPI Consistency Results

| Check | Result |
|---|---|
| Canonical event type storage | Pass; outbox `event_type` retains the contract name |
| Event identity and version | Pass |
| Aggregate identity and version support | Pass; aggregate version is held by business tables and event contract payload/headers as governed |
| Correlation and causation identity | Pass |
| Event occurrence time | Pass |
| Payload and headers | Pass; object-valued `jsonb` with typed routing/recovery columns |
| At-least-once handling | Pass; inbox deduplication and payload hash are durable |
| Exactly-once claim | Pass; no such claim is made |
| Per-service publication ownership | Pass; no shared outbox exists |

Outbox persistence is contract-capable without making database JSON the schema authority. AsyncAPI and the schema-registry decision continue to govern event payload compatibility.

## Validation Results

| Validation | Result | Evidence or qualification |
|---|---|---|
| PostgreSQL syntax | Pass with environment qualification | Static statement, delimiter, PostgreSQL feature, dependency-order, and transaction-boundary review passed; live PostgreSQL 16 execution unavailable locally |
| Duplicate table names | Pass | 42 definitions, 42 unique qualified names |
| Duplicate index names | Pass | 114 definitions, 114 unique names |
| Duplicate constraint names | Pass | 282 named definitions, 282 unique names |
| Broken SQL table references | Pass | Every `ALTER TABLE`, index target, trigger target, and local foreign-key target is created earlier in migration order |
| Cross-service foreign keys | Pass | Zero detected |
| Missing primary keys | Pass | Zero; all 42 tables have UUID primary keys |
| Missing ownership | Pass | All eight schemas and all non-obvious operational tables declare/document ownership |
| Invalid canonical status values | Pass | Six SQL sets match OpenSpec, OpenAPI, and AsyncAPI spellings |
| Nullable inconsistencies | Pass | Required identity/current state is non-null; lifecycle and failure/evidence fields are conditionally constrained |
| Money precision | Pass | All monetary values use `numeric(14,2)` and non-negative checks |
| Timestamp consistency | Pass | UTC-capable `timestamptz` and lifecycle-order checks used throughout |
| Index coverage | Pass | Required access paths, local FKs, states, time ranges, active work, correlation, messaging, expiry, and soft-delete filters covered |
| Redundant indexes | Pass | No explicit index duplicates a primary/unique key definition; deliberate differently ordered access paths are documented by workload |
| Outbox/inbox deduplication | Pass | Outbox event UUID primary keys; inbox uniqueness on `(event_id, consumer_name)` |
| OpenSpec persistent entity coverage | Pass | Every canonical persistent model represented; intentionally operational records documented |
| Broken Markdown links | Pass | All relative links in the two database documents resolve after report creation |

## Files Created

- `database/sql/001_initial_schema.sql`
- `database/sql/002_indexes.sql`
- `database/sql/003_constraints.sql`
- `database/sql/004_seed_reference_data.sql`
- `database/sql/005_outbox_inbox.sql`
- `database/migrations/README.md`
- `database/SCHEMA_REPORT.md`

## Files Modified

- `docs/database-design.md`

## OpenSpec Files Modified

None. The authoritative documents and existing OpenAPI/AsyncAPI contracts supplied enough information; no real omission or contradiction required an OpenSpec change.

## Assumptions

- One physical PostgreSQL deployment may host the eight schemas for this educational baseline, but each schema is treated as an exclusive service database boundary with separate runtime grants. Production may isolate them into separate databases without changing ownership semantics.
- The application supplies UUIDs, updates `updated_at`, performs `version` comparison/increment, and writes aggregate, History, and outbox records atomically.
- `clock_timestamp()` provides the database-recorded UTC instant represented by `timestamptz`; clients do not rely on a local display timezone.
- Address validation values (`VALIDATED`, `UNVALIDATED`) and technical processing states are operational controls, not additions to canonical business status models.
- Exact operation scopes, actor scopes, provider codes, retention durations, capacity thresholds, and database role names are deployment- or policy-owned values and are not seeded speculatively.
- Payment provider reconciliation and external reference assignment may be asynchronous, so provider and reconciliation fields remain nullable until their relevant lifecycle point.

## Warnings

- Live execution and rollback rehearsal against PostgreSQL 16 were not possible in this environment because `psql`/PostgreSQL were absent and the locally installed Docker engine was not running. CI must execute all five migrations on an empty PostgreSQL 16 database and inspect the resulting catalog before release.
- ADR-019 intentionally leaves exact retention/anonymization durations unresolved. Production-like personal or operational data remains prohibited until every storage class has an approved policy.
- This baseline uses ordinary transactional index creation for an empty database. Equivalent changes on populated production tables require workload-specific concurrent-index migrations.
- Constraint checks cannot by themselves enforce the full directed status-transition graphs or distributed prerequisites. Owning-service transactions, optimistic concurrency, History, inbox handling, and reconciliation remain mandatory.
- Physical capacity, partitioning thresholds, archive tiers, backup objectives, and provider-specific payload limits require measured workload data; premature partitioning is intentionally absent.

## Remaining Risks

- High-volume outbox, inbox, History, notification-attempt, and map-cache growth could increase vacuum, index, and retention pressure until workload-specific capacity plans are approved.
- Retained `jsonb` payloads may contain PII or provider-sensitive data unless producers apply the documented minimization and classification rules.
- Cross-service identifier integrity is eventual by design; missed events or prolonged downstream outages require reconciliation and replay operations.
- Long-running compatibility windows can increase dual-shape storage and migration complexity.
- Human and workload identity attribution depends on platform identity controls outside SQL; nullable actor identifiers must be interpreted with actor type and service provenance.

## Recommended Release Gates

1. Execute migrations in numeric order against a clean PostgreSQL 16 instance and validate the catalog counts reported here.
2. Rehearse forward correction, restore, and expand-and-contract deployment with representative data volumes and rolling service versions.
3. Approve retention/anonymization, Kafka replay, dead-letter, cache, telemetry, replica, and backup policies before production-like data.
4. Define service runtime, migration, read-only operational, and backup roles in deployment-specific security configuration without committing credentials.
5. Benchmark primary queries and outbox/inbox polling, then confirm index use with `EXPLAIN (ANALYZE, BUFFERS)` before capacity sign-off.
6. Add automated contract-to-database checks for canonical statuses, UUID/decimal/time formats, event ownership, and migration checksums to CI.
