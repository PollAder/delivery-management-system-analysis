# Integrations

## Integration Model

The system combines authenticated REST interactions, Kafka event choreography, and provider-specific adapters. Every integration has one accountable owning service; external responses cannot directly change another service's state.

## Synchronous Integrations

| Caller / actor | Target | Purpose | Authority |
|---|---|---|---|
| Customer, Courier, Warehouse Employee, Support Operator | Owning services | Queries and explicit commands | [OpenAPI](../api/openapi/openapi.yaml) |
| Payment Service | Payment Provider | Authorization, void, and query-based reconciliation | Payment Service remains Payment authority |
| Notification Adapter Service | Notification Service | Deliver notifications and classify provider outcome | Adapter owns attempt records; notification failure does not reverse business state |
| Delivery/Assignment services | Map Adapter Service | Geocoding and advisory route estimates | Map data is not proof of serviceability |
| Map Adapter Service | Map Provider | Provider-isolated lookup | Adapter owns caching/failure isolation, not Address or Delivery state |
| All ingress/workloads | trusted Identity Provider capability | Authenticate humans and workloads | Product/approach remains unselected |

## Asynchronous Integrations

Kafka distributes Order, Payment, preparation, Delivery, Courier, Assignment, notification, and map event families. Each event has one producer and documented consumers. The [event catalog](event-catalog.md) describes all 32 events, and [AsyncAPI](../api/asyncapi/asyncapi.yaml) defines their schemas and channels.

## Failure and Retry Approach

- Apply bounded timeouts, concurrency limits, exponential backoff with jitter where safe, circuit breakers, and health metrics per dependency.
- Retry only transient failures. Permanent rejection becomes a stable business or operational outcome.
- Payment timeout remains `PENDING` and uses provider-query reconciliation; no duplicate authorization or callback API is assumed.
- Kafka consumers use durable inbox deduplication, retry topics, dead-letter topics, authorized replay, and reconciliation.
- Notification failure stays visible and retryable without rolling back successful business transitions.

## Security

All calls require encrypted transport, validated peer identity, least-privilege authorization, secret rotation, sanitized telemetry, and purpose-limited PII. Any future provider callback requires an OpenSpec-first decision plus signature validation, timestamp tolerance, replay protection, and idempotent reconciliation.

## Navigation

[C4 integration landscape](../diagrams/c4/integration-landscape.puml) · [Messaging](messaging.md) · [Security](security.md) · [OpenSpec integrations](../.openspec/integrations.md)
