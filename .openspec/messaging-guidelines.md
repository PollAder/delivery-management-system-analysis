# Kafka Messaging Guidelines

## Purpose
Define conventions for reliable, evolvable Kafka communication.

## Scope
Topics, events, schemas, ordering, retries, dead-letter handling, and tracing.

## Assumptions
- Kafka is selected by ADR-002.
- Concrete schemas and infrastructure configuration are future artifacts.

## Conventions
- Topic names use `dms.<bounded-context>.<event-family>.v<major>` in lowercase kebab-case segments. A service publishes only events for facts it owns.
- Event type names use PascalCase past-tense facts, such as `OrderCreated`; never name an event as an imperative command.
- Every envelope contains event ID, event type, schema version, occurrence time, producer, aggregate type/ID, Correlation ID, causation ID, and payload. Request ID may be included for diagnostics but is not the Correlation ID.
- Schemas are registered and compatibility-checked. Add optional fields compatibly; breaking semantic or structural changes require a new major topic/schema version and migration period.
- Partition by aggregate identifier when per-aggregate ordering is required. Consumers must not assume global ordering and must handle stale or duplicate events.
- Consumer processing is idempotent. Commit progress only after durable business effect; use inbox/deduplication where necessary.
- Retry transient failures with bounded exponential backoff and jitter, preferably through delayed retry topics. Do not retry validation, incompatible schema, or permanent business failures.
- After retry exhaustion, send the original message plus sanitized failure metadata to a dedicated dead-letter topic. Alert, retain, inspect, and replay only after cause correction; replay remains idempotent.
- Do not place secrets or unnecessary PII in events. Apply retention and access controls by data classification.

## Delivery and Transaction Semantics
- The system assumes at-least-once delivery. “Exactly once” is a business-effect property produced by local transactions, outbox publication, idempotent consumers, and invariant checks; Kafka transport settings alone do not satisfy it.
- Producers use acknowledgements and durability settings appropriate to NFR-006, stable event IDs across publication retry, and idempotent production where supported. An event is not externally observable before its owning state commits.
- Consumers process one partition record in order, make the local business effect and inbox/checkpoint durable, then advance the offset. Poison records must not block a partition forever; retry/dead-letter handling preserves order implications explicitly.
- A consumer group identifies one logical subscription owned by one service and use case. Independent projections use independent groups; instances of one subscription share its group.

## Schema and Envelope Governance
- Event type and topic are separately governed: one event family topic may carry multiple explicitly allow-listed event types with the same aggregate ordering requirement.
- Every field has defined type, required/optional status, semantic meaning, data classification, source of truth, and evolution rule. Monetary values use exact decimal semantics plus currency; timestamps distinguish occurrence, publication, and receipt time.
- Event ID is globally unique and immutable. Aggregate version is mandatory for ordered mutable aggregates and enables stale/gap detection. Producer name and schema version use stable registered values.
- Default values cannot change the meaning of an already published schema. Removing/renaming a field, changing units, narrowing allowed values, or changing optionality is breaking even if serialization remains possible.
- Consumers validate envelope and schema before business handling. Unknown event types, incompatible schemas, impossible owner claims, and invalid required fields are permanent failures.

## Topics, Capacity, and Retention
- Topic partition count, replication, minimum in-sync replicas, retention, compaction, and maximum message size are documented per topic before creation. Partition count must support NFR throughput plus failure headroom without relying on global ordering.
- Event payloads contain facts needed by authorized consumers but avoid unbounded collections and large binary data. Oversized facts use a later approved claim-check pattern; arbitrary external URLs are forbidden.
- Compaction is used only where keyed latest-state semantics are explicitly intended. Tombstones, if used, have defined privacy, replay, and consumer behavior; ordinary domain-event topics are not silently compacted.
- Retention must cover maximum outage, replay, investigation, and privacy constraints. Increasing retention for PII requires security review.

## Retry, Dead Letter, and Replay Operations
- Retry classification is owned by the consumer. Retry metadata includes original topic/partition/offset, first and latest failure time, attempt count, sanitized code, and next eligibility time without mutating the original event identity.
- A dead-letter record is access-controlled and traceable to the original event. Alert ownership, triage deadline, retention, correction procedure, replay authorization, and replay audit are mandatory.
- Replay uses a named runbook, bounded rate, isolated consumer identity where needed, and a defined start/end position. Replays must not resend external side effects without idempotency/reconciliation protection.
- Consumer lag, retry age, dead-letter count, oldest unprocessed event, processing latency, and deduplication/conflict outcomes are measured per subscription.

## Security and Ownership
- Kafka authentication uses workload identity; authorization grants producers write access only to owned topics and consumers read access only to required topics/groups. Administrative privileges are separate and audited.
- Sensitive fields use field-level protection or are omitted when topic-level access is too broad. Logs and dead-letter metadata follow the same classification as the original event.
- The producing service owns event semantics and compatibility; platform operations own cluster availability; each consuming service owns its processing, lag, retries, dead letters, and replay decisions.

## Related Documents
[architecture.md](architecture.md), [error-handling.md](error-handling.md), [security.md](security.md), [coding-conventions.md](coding-conventions.md).
