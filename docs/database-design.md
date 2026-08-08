# Database Design

## Purpose and Scope

This document explains the PostgreSQL 16+ persistence design derived from OpenSpec. It covers physical ownership, integrity, transaction boundaries, concurrency, event publication and consumption, operational access, and evolution. The SQL migrations remain the executable definition; OpenSpec remains the authority for business meaning.

## Design Principles

- Each microservice exclusively owns one PostgreSQL schema and accesses other services only through documented REST or Kafka contracts. Cross-schema foreign keys, shared business tables, and direct cross-service reads are prohibited.
- Canonical entity, field, status, and service names retain their OpenSpec meaning. Physical SQL names use `snake_case` without changing domain terminology.
- Business identifiers and primary keys use UUIDs. UTC instants use `timestamptz`. Money uses `numeric(14,2)` with three-character currency codes and no floating-point representation.
- Mutable aggregates carry a positive `version`; immutable OrderItem and History records reject updates and deletes at the database boundary.
- Canonical business statuses use constrained `varchar`. This keeps the six independently governed status models explicit, transactional, and easier to evolve safely than PostgreSQL enums while avoiding shared status tables.
- `jsonb` is limited to variable snapshots, metadata, provider details, and message bodies whose schema is governed at a contract boundary. Query-critical identifiers and state remain typed columns.
- `deleted_at` is used only where a locally owned record can be retired without destroying required evidence. Orders, financial records, fulfillment records, History, messages, and attempts are retained or anonymized under approved policy rather than casually soft-deleted.

## Service-to-Schema Ownership

| PostgreSQL schema | Owning service | Owned business or operational records | Read/write responsibility | Integration boundary |
|---|---|---|---|---|
| `order_service` | Order Service | Customer, Address, Order, OrderItem, Order History | Sole authority for order intent, snapshots, overall Order status, and cancellation convergence | Customer/Support REST; Payment, Warehouse, and Delivery events |
| `payment_service` | Payment Service | Payment, Payment History | Sole authority for authorization, reconciliation, voiding, and provider references | Support REST, Order events, Payment Provider |
| `warehouse_service` | Warehouse Service | warehouse preparation state and History | Sole authority for preparation workflow and Warehouse Employee actions | Warehouse REST and Order/Payment events |
| `delivery_service` | Delivery Service | Delivery, Delivery History | Sole authority for pickup, handoff, confirmation, failure, and cancellation | Customer/Courier/Support REST, fulfillment events, Map Adapter REST |
| `courier_service` | Courier Service | Courier, courier reservation, Courier History | Sole authority for eligibility, availability, reservation, and commitment | Courier/admin REST, assignment/delivery events |
| `assignment_service` | Assignment Service | Assignment, Assignment History | Sole authority for offers, responses, expiry, failure, and reassignment | Courier REST, delivery/courier events, Courier and Map Adapter REST |
| `notification_adapter_service` | Notification Adapter Service | notification attempts | Sole authority for provider-facing notification delivery attempts; owns no business status | Business-event consumers and Notification Service |
| `map_adapter_service` | Map Adapter Service | safe map lookup cache | Sole authority for provider isolation, freshness, and safe cached responses; owns no business truth | Delivery/Assignment REST and Map Provider |

Every schema additionally owns local `idempotency_records`, `outbox_events`, and `inbox_events`. These are not shared infrastructure tables: each service writes, operates, retains, and migrates its own copies.

## Canonical Table Inventory

| Schema | Tables |
|---|---|
| `order_service` | `customers`, `addresses`, `orders`, `order_items`, `order_history`, `idempotency_records`, `outbox_events`, `inbox_events` |
| `payment_service` | `payments`, `payment_history`, `idempotency_records`, `outbox_events`, `inbox_events` |
| `warehouse_service` | `preparations`, `preparation_history`, `idempotency_records`, `outbox_events`, `inbox_events` |
| `delivery_service` | `deliveries`, `delivery_history`, `idempotency_records`, `outbox_events`, `inbox_events` |
| `courier_service` | `couriers`, `courier_reservations`, `courier_history`, `idempotency_records`, `outbox_events`, `inbox_events` |
| `assignment_service` | `assignments`, `assignment_history`, `idempotency_records`, `outbox_events`, `inbox_events` |
| `notification_adapter_service` | `notification_attempts`, `idempotency_records`, `outbox_events`, `inbox_events` |
| `map_adapter_service` | `map_lookups`, `idempotency_records`, `outbox_events`, `inbox_events` |

Customer, Address, Order, OrderItem, Payment, Delivery, Courier, Assignment, and service-local History are all persistently represented. Warehouse preparation is intentionally an operational `preparations` record rather than a newly named core entity. Notification attempts and cached map results are likewise adapter operational records, as required by the domain model.

## Key Relationships and Integrity

Only relationships inside an owning boundary use foreign keys. Within Order Service, Address and Order belong to Customer; OrderItem and Order History belong to Order. Payment History belongs to Payment, preparation History to preparation, Delivery History to Delivery, courier reservation and Courier History to Courier, and Assignment History to Assignment. These keys are indexed where they are not already covered by uniqueness.

References such as `order_id` in Payment, preparation, and Delivery; `courier_id` and `delivery_id` in Assignment; and event aggregate identifiers are cross-service identities, not database foreign keys. Their validity is established by owned commands, consumed facts, inbox deduplication, versions, and reconciliation. Partial unique constraints enforce one Payment per Order, one preparation per Order, one Delivery per Order, one active Assignment per Delivery, and one active reservation per Courier where the current scope requires those invariants.

Business checks enforce canonical statuses, positive quantities and versions, safe monetary precision, chronological lifecycle timestamps, cancellation combinations, authorization evidence, provider-reference uniqueness, and delivery-confirmation evidence. State-transition legality remains service logic because a row-level check cannot validate an ordered transition; immutable History provides the durable evidence used to audit that logic.

## Transaction Boundaries and Consistency Model

An aggregate mutation, its History append, and its outbox append occur in one local database transaction. No transaction spans schemas or services. Kafka delivery and synchronous REST interactions therefore produce eventual consistency between bounded contexts. Consumers apply invariant and aggregate-version checks, store inbox evidence, and update only their local state. Operational reconciliation detects stuck outbox rows, missing expected outcomes, contradictory projections, and unresolved workflow age.

The choreography defined in OpenSpec remains authoritative: an Order does not advance by reading another schema, and no adapter invents a core status. Database constraints protect local facts but do not simulate distributed transactions or claim exactly-once delivery.

## Idempotency

Each service persists idempotency by actor scope, operation scope, and idempotency key. The request hash detects unsafe key reuse; processing state distinguishes in-progress, completed, and failed attempts; the recorded HTTP status and response payload/reference replay the original outcome; expiry bounds retention. A unique constraint prevents duplicate command processing within the same scopes.

Event consumers deduplicate by `(event_id, consumer_name)` in their local inbox. The inbox records payload hash, message type, receipt and processing times, technical processing state, retry count, last error, and correlation context. Duplicate delivery is expected under at-least-once messaging; duplicate business effect is prohibited.

## Optimistic Locking

Mutable aggregates start with `version = 1`, constrained to positive values. An update uses the equivalent of `WHERE id = :id AND version = :expected_version`, changes only after validating the requested transition, increments `version` atomically, and verifies that exactly one row changed. A zero-row result is a stale write and produces the OpenAPI concurrency outcome without History or outbox side effects. This pattern corresponds to the OpenAPI precondition headers and event aggregate versions.

## Transactional Outbox and Consumer Inbox

Every service has an outbox containing event identity, aggregate identity, canonical event type and version, payload, headers, correlation and causation identity, occurrence/creation/publication times, retry state, and last error. Polling indexes prioritize unpublished or retryable records. Publication marks the same row `PUBLISHED`; it does not delete evidence immediately.

Every service also has the inbox described above. Inbox uniqueness supplies durable deduplication, while processing-state indexes support recovery. Outbox and inbox states are technical persistence states, not canonical business statuses. Retention must exceed the maximum retry, replay, and duplicate-arrival horizon and must be approved before production-like data is introduced.

## History Model

Order, Payment, preparation, Delivery, Courier, and Assignment have service-local History tables. A row records the subject aggregate, prior/new canonical status where relevant, action type, actor type and optional actor identifier, reason, transition instant, Request ID, Correlation ID, causation identity, source service, and optional structured metadata. History belongs to the subject-owning service and is append-only; update and delete triggers reject mutation. Corrections are new records, never rewrites. Cross-service support views may correlate records by identifiers but are non-authoritative projections.

## Deletion, Retention, and Privacy

Customer, Address, and Courier support controlled retirement using `deleted_at`; default access paths filter active records. Soft deletion does not relax uniqueness, ownership, auditing, or active-work invariants. Anonymization must retain the minimum evidence required for active and audited Orders and financial/fulfillment obligations without silently rewriting immutable snapshots or History.

Exact retention and anonymization durations remain intentionally unassigned because ADR-019 requires approval by the Business Owner, Compliance/Security Reviewer, and legal stakeholders. Until then, production-like personal or operational data is prohibited. The eventual policy must cover service tables, idempotency data, outbox/inbox, Kafka, dead-letter records, telemetry, caches, replicas, and backups.

## Indexing Strategy

Primary and unique indexes serve identity and duplicate prevention. Additional indexes cover customer/order queries, local foreign keys, canonical status queues, time ranges, provider transaction lookup, warehouse work, courier availability and reservations, active delivery and Assignment lookup, History chronology, correlation tracing, soft-delete filters, map-cache expiry, notification retries, idempotency expiry, outbox polling, and inbox recovery.

Partial indexes target selective active or pending states, including current assignments, current reservations, unpublished outbox records, and undeleted Customer/Address/Courier rows. Index definitions intentionally avoid duplicating primary/unique indexes. Production additions on populated tables follow measured query plans and use `CREATE INDEX CONCURRENTLY` outside a transaction where necessary.

## Security and Operational Access

- A controlled migration role owns DDL; it is separate from every runtime identity.
- Each runtime service role has least-privilege access only to its own schema. Cross-service database grants are prohibited.
- A separately approved read-only operational role is audited, time-bounded where supported, and restricted or masked for PII. It is not an integration interface.
- Connections use encrypted transport with certificate and hostname validation. Storage, replicas, snapshots, and backups rely on platform-managed encryption at rest.
- Customer contact, address data, Courier contact, provider responses, notification payloads, and metadata are classified and minimized. Operational logging must not expose raw secrets or unnecessary PII.
- Administrative changes and privileged reads are attributable to workload and, for delegated operations, human identity. History and database audit evidence are access-controlled.
- Backup restore access is separately privileged and audited. Credentials and keys come from managed secret storage and never appear in SQL or repository files.

## Migration Approach

The baseline runs in numeric order: core structures, indexes, local integrity constraints, the intentionally empty reference-data migration, then per-service idempotency/outbox/inbox structures with their local constraints and indexes. Applied migration checksums are immutable. Later evolution follows expand, backfill, switch, and contract phases; favors forward correction; preserves rolling-deployment compatibility; and subjects destructive changes to explicit OpenSpec review and restore evidence.

Canonical status evolution changes constrained-varchar checks only after OpenSpec approval. Large indexes on populated databases are created concurrently in non-transactional migrations. Full policy is in the [migration strategy](../database/migrations/README.md).

## Contract Traceability

REST contract fields and behavior are traced to [OpenAPI](../api/openapi/openapi.yaml): UUID identifiers map to `uuid`, money to decimal `numeric`, timestamps to UTC `timestamptz`, status strings to canonical checks, idempotency commands to durable records, and conditional updates to aggregate `version`. Database-only audit and provider-operational fields are not automatically exposed by an API.

Kafka payload identities, event types, correlation/causation context, versions, and timestamps are traced to [AsyncAPI](../api/asyncapi/asyncapi.yaml) and the [event catalog](event-catalog.md). Outbox payloads retain the contract body as `jsonb`, while contract-critical routing, identity, lifecycle, and recovery attributes remain typed columns. Database schema evolution does not authorize an event-schema change, and event evolution does not authorize a domain-model change without OpenSpec first.

## Authoritative References

- [Domain model](../.openspec/domain-model.md)
- [Business rules](../.openspec/business-rules.md)
- [Status models](../.openspec/status-models.md)
- [Architecture](../.openspec/architecture.md)
- [Microservices](../.openspec/microservices.md)
- [Database guidelines](../.openspec/database-guidelines.md)
- [Messaging guidelines](../.openspec/messaging-guidelines.md)
- [Security](../.openspec/security.md)
- [Non-functional requirements](../.openspec/non-functional-requirements.md)
- [Architecture decisions](../.openspec/decisions.md)
