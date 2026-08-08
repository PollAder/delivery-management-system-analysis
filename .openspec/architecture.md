# Architecture

## Purpose
Define the system-wide architecture principles and ownership model.

## Scope
Service boundaries, synchronous and asynchronous communication, consistency, resilience, and trace propagation.

## Assumptions
- Services are independently deployable logical components.
- PostgreSQL is the intended persistence technology per ADR-004.

## Architecture Style
The system uses domain-aligned microservices. REST supports immediate queries and commands where a caller needs an acceptance/result. Kafka distributes immutable domain events and decouples cross-context workflows.

## Bounded Contexts and Service Ownership
| Bounded context | Owning service | Authority |
|---|---|---|
| Order Management | Order Service | Customer, Address, Order, OrderItem |
| Payment Management | Payment Service | Payment |
| Warehouse Management | Warehouse Service | Warehouse preparation state |
| Delivery Management | Delivery Service | Delivery and History records about Delivery |
| Courier Management | Courier Service | Courier |
| Assignment Management | Assignment Service | Assignment |
| Notification Integration | Notification Adapter Service | Notification delivery attempts |
| Map Integration | Map Adapter Service | Cached provider-derived route/geocode data |

No service reads or writes another service's database. Shared identifiers are references, not foreign-key ownership across databases.

History is a service-local entity family rather than a centralized shared store. The service that owns the subject aggregate owns its History records; Delivery Service therefore owns Delivery History, Order Service owns Order History, and so on. Cross-service support views are projections assembled from authorized APIs or events and are not authoritative.

## Communication and Consistency
- A service commits its local state and event publication intent atomically using a transactional outbox or equivalent guarantee.
- Consumers are idempotent and track processed event identity.
- Cross-service workflows are eventually consistent; local transactions never span services.
- Compensating actions or explicit failure states handle partial progress.
- REST retries obey idempotency and timeout rules; Kafka retries obey [messaging-guidelines.md](messaging-guidelines.md).

## Workflow Coordination and Dependency Rules
The fulfillment workflow uses event choreography with Order Service observing milestone events to maintain the overall Order status. Each service decides only transitions for information it owns. No service waits synchronously for a downstream service while holding a database transaction. Cycles in the business event flow are permitted only as request/fact pairs with distinct ownership; synchronous service dependency cycles are forbidden. If choreography becomes operationally unmanageable, an explicit ADR must select and own an orchestrator before implementation.

Cancellation is a distributed process, not a cross-service transaction. Order Service records an accepted cancellation intent and publishes `OrderCancellationRequested`; owning services cancel or compensate eligible work and publish outcomes. Order becomes `CANCELLED` only after required cancellation outcomes are known or policy explicitly permits an operationally pending compensation. The system must expose incomplete convergence and must not report false finality.

## Availability and Scalability Boundaries
Services remain stateless outside their owned durable stores. Kafka partitions, consumer groups, database capacity, caches, and provider quotas are scaled independently. Backpressure, bounded queues, load shedding, and per-dependency circuit breakers prevent one slow dependency from exhausting the platform. Read replicas or projections may serve non-authoritative queries but never accept authoritative writes.

## Tracing and Identifiers
Every ingress creates or validates a Request ID and accepts or creates a Correlation ID. Both propagate through REST metadata, events, structured logs, traces, and History where operationally relevant. Event identity and causation identity remain distinct.

## Related Documents
[microservices.md](microservices.md), [decisions.md](decisions.md), [messaging-guidelines.md](messaging-guidelines.md), [non-functional-requirements.md](non-functional-requirements.md).
