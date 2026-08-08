# Messaging

## Kafka Model

Kafka carries 32 canonical events across eight producer-owned topic families. [AsyncAPI 3.0](../api/asyncapi/asyncapi.yaml) defines channels, messages, headers, payloads, security, examples, and operations; the [event catalog](event-catalog.md) explains business meaning and consumers.

## Contract Rules

- A service publishes only a fact it owns, after durably committing that fact.
- `aggregateId` is the Kafka partition key, preserving order for one source aggregate.
- The envelope keeps Event ID, aggregate/version, Correlation ID, causation ID, trace ID, producer, event version, and occurrence time distinct.
- Delivery is at least once. Consumers deduplicate by Event ID and still enforce current-state and aggregate-version invariants.
- Compatible evolution is registry-governed; the concrete serialization technology remains a pre-implementation decision.

## Reliability

Producers use a transactional outbox or equivalent atomic guarantee. Consumers use a durable inbox, bounded retry topics, dead-letter topics, and authorized replay. Sequence gaps, ownership conflicts, payload conflicts, stale events, and missing dependent identifiers are recorded and reconciled rather than silently skipped.

## Security and Operations

Topic permissions separate producers, consumers, replay operators, and schema governance. Transport is encrypted, payloads are minimized/classified, and dead-letter records preserve sanitized diagnostics. Metrics cover publication lag, consumer lag, retries, dead letters, duplicates, schema rejection, and replay.

## Navigation

[AsyncAPI report](../api/asyncapi/ASYNCAPI_REPORT.md) · [Event examples](../examples/events/) · [Duplicate-event scenario](../examples/scenarios/kafka-duplicate-event.md) · [Messaging guidelines](../.openspec/messaging-guidelines.md)
