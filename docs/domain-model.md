# Domain Model

## Canonical Entities

| Entity | Purpose | Owner | Important relationships / invariants |
|---|---|---|---|
| Customer | Person creating and receiving Orders | Order Service | Owns Addresses and Orders; protected PII |
| Address | Structured delivery destination | Order Service | Belongs to Customer; Order stores an immutable snapshot |
| Order | Coordinates delivery intent and overall progress | Order Service | Aggregate root for OrderItems and Address snapshot; one Payment and one Delivery in scope |
| OrderItem | Immutable requested-item snapshot | Order Service | Belongs to one Order; correction requires cancellation/new Order |
| Payment | Provider authorization record for one Order | Payment Service | One successful authorization at most; no settlement/refund model |
| Delivery | Movement and confirmation of one prepared Order | Delivery Service | One per Order; sequential Assignments; explicit confirmation |
| Courier | Person eligible to perform Deliveries | Courier Service | Availability/reservation/commitment authority |
| Assignment | Time-bounded offer and commitment | Assignment Service | Links one Courier and one Delivery; at most one active Assignment per Delivery |
| History | Immutable evidence of state changes/privileged actions | Service owning the subject aggregate | Service-local family, never a shared writer/database |

Warehouse preparation, courier reservation, notification attempts, and map lookups are documented operational records, not additional canonical core entities.

## Aggregate Boundaries

Order owns OrderItems and its Address snapshot atomically. Payment, Delivery, Courier, and Assignment are separate aggregate roots. Cross-service IDs are references validated through trusted APIs/events and reconciliation; they do not form database foreign keys or one distributed aggregate.

## Lifecycle and Evidence

Mutable aggregates use optimistic versions. Every status transition and privileged correction appends History with actor/system identity, reason, time, Request ID, Correlation ID, causation identity, and source service. Terminal facts are not rewritten; correction adds evidence.

## Views

[Conceptual ERD](../diagrams/erd/system-conceptual.puml) · [Logical ERD](../diagrams/erd/system-logical.puml) · [Physical ERDs](../diagrams/erd/README.md) · [Authoritative domain model](../.openspec/domain-model.md)

