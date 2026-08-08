# Architecture Overview

## Architecture Style

The Delivery Management System uses eight domain-aligned microservices with exclusive state ownership. REST handles synchronous actor queries and commands; Kafka carries owned domain facts that coordinate fulfillment through event choreography. The design intentionally accepts eventual consistency instead of sharing databases or using distributed transactions.

## Boundaries and Ownership

Each service owns one bounded context, one PostgreSQL schema, its aggregate transitions, History, idempotency records, outbox, and inbox. Cross-service identifiers are references, not database relationships. Order Service observes milestones to maintain overall Order state but cannot decide Payment, preparation, Delivery, Courier, or Assignment facts owned elsewhere.

See the [service catalog](microservices.md), [C4 Container view](../diagrams/c4/container.puml), and [database design](database-design.md).

## Communication

- **REST:** versioned `/v1` resources, OAuth authorization, Request ID and Correlation ID, cursor pagination, stable errors, Idempotency keys, ETags, and `If-Match` preconditions. [OpenAPI](../api/openapi/openapi.yaml) defines 34 operations.
- **Kafka:** eight producer-owned topic families and 32 canonical events with aggregate partition keys, schemas, correlation/causation metadata, at-least-once delivery, retries, dead-letter handling, and replay controls. [AsyncAPI](../api/asyncapi/asyncapi.yaml) is the contract.
- **External providers:** Payment, Notification, and Map capabilities are isolated behind the owning/adapter services. Provider failure never grants another service authority over business state.

## Consistency and Reliability

An aggregate change, History append, and outbox record commit in one local transaction. Consumers record inbox evidence, deduplicate by Event ID, validate producer ownership and aggregate version, and update only local state. Idempotency keys make command retries safe. Optimistic concurrency ensures that acceptance/expiry, pickup/cancellation, and confirmation races have one winner while stale commands fail without side effects.

## Observability and Security

Correlation ID spans the business flow while Request, event, causation, trace, and span identities remain distinct. Structured telemetry follows OpenTelemetry-compatible concepts. Human and workload identities are separate; owning services enforce deny-by-default scopes and resource authorization. Network and sensitive stored data require encryption, and privileged actions require immutable evidence.

## Deliberate Boundaries

No API Gateway, central orchestrator, provider callback API, shared business database, automatic Delivery confirmation, cloud vendor, Kubernetes platform, or physical deployment topology is selected. These omissions preserve documented decisions rather than indicating missing diagrams.

## Architecture References

- [C4 diagram set](../diagrams/c4/README.md)
- [Architecture Decisions](../.openspec/decisions.md)
- [OpenAPI](../api/openapi/openapi.yaml) and [AsyncAPI](../api/asyncapi/asyncapi.yaml)
- [Database design](database-design.md)
- [Sequence diagrams](../diagrams/sequence/README.md)
- [Final QA report](../FINAL_QA_REPORT.md)

