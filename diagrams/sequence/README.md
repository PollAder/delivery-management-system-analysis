# Sequence diagrams

## Purpose

This set documents synchronous commands, asynchronous event choreography, local persistence transactions, external-provider behavior, and recovery paths for the Delivery Management System. OpenSpec remains authoritative for business meaning; OpenAPI governs synchronous Delivery Management System operations, AsyncAPI and the event catalog govern Kafka interactions, and SQL governs persistence behavior.

## Diagram inventory

| Filename | Business scenario | Primary services | Related OpenAPI operations | Related events | Related business rules |
|---|---|---|---|---|---|
| [order-creation-and-payment-authorization.puml](order-creation-and-payment-authorization.puml) | Create a valid Order and authorize Payment asynchronously | Order Service, Payment Service | `createOrder` | `OrderCreated`, `PaymentAuthorizationPending`, `PaymentAuthorized`, `PaymentAuthorizationFailed` | BR-002, BR-003, BR-009, BR-019, BR-020, BR-022, BR-030 |
| [warehouse-preparation.puml](warehouse-preparation.puml) | Consume authorization and complete, fail, retry, or dead-letter preparation work | Payment Service, Warehouse Service | `startPreparation`, `completePreparation`, `failPreparation` | `PaymentAuthorized`, `OrderPreparationStarted`, `OrderPrepared`, `WarehousePreparationFailed` | BR-001, BR-009, BR-014, BR-015, BR-030, BR-031, BR-035, BR-036 |
| [delivery-creation-and-courier-assignment.puml](delivery-creation-and-courier-assignment.puml) | Create Delivery, reserve a Courier, create one active Assignment, and accept or recover | Delivery Service, Assignment Service, Courier Service | `listCouriers`, `acceptAssignment` | `OrderPrepared`, `DeliveryCreated`, `CourierReservationRequested`, `CourierReserved`, `CourierReservationRejected`, `CourierAssigned`, `AssignmentAccepted`, `AssignmentExpired`, `AssignmentFailed` | BR-010–BR-013, BR-016, BR-024, BR-025, BR-029–BR-031, BR-035 |
| [courier-acceptance-and-pickup.puml](courier-acceptance-and-pickup.puml) | Authenticate the offered Courier, accept Assignment, and record pickup | Assignment Service, Courier Service, Delivery Service, Order Service | `acceptAssignment`, `recordDeliveryPickup` | `AssignmentAccepted`, `DeliveryPickedUp` | BR-009, BR-012, BR-024, BR-026, BR-029, BR-031, BR-032 |
| [delivery-completion-and-customer-confirmation.puml](delivery-completion-and-customer-confirmation.puml) | Record handoff, require explicit Customer confirmation, complete Delivery and converge Order | Delivery Service, Order Service, Notification Adapter Service | `recordDeliveryHandoff`, `confirmDelivery` | `DeliveryDelivered`, `DeliveryConfirmed`, `DeliveryCompleted`, `OrderCompleted`, `NotificationDeliveryFailed` | BR-006, BR-007, BR-009, BR-017, BR-027, BR-028, BR-033, BR-038 |
| [order-cancellation.puml](order-cancellation.puml) | Cancel across supported phases and converge distributed compensation | Order, Payment, Warehouse, Assignment, Delivery services | `requestOrderCancellation` | `OrderCancellationRequested`, `PaymentAuthorizationVoidPending`, `PaymentAuthorizationVoided`, `WarehousePreparationCancelled`, `AssignmentCancelled`, `DeliveryCancelled`, `OrderCancelled` | BR-004, BR-005, BR-009, BR-023, BR-029, BR-032, BR-037 |
| [payment-reconciliation.puml](payment-reconciliation.puml) | Resolve an ambiguous provider result without duplicate authorization | Payment Service, Order Service | `reconcilePayment` | `PaymentAuthorized`, `PaymentAuthorizationFailed` | BR-002, BR-009, BR-022, BR-029, BR-030, BR-036 |
| [kafka-duplicate-processing.puml](kafka-duplicate-processing.puml) | Demonstrate at-least-once delivery, deduplication, retry, dead letter, and replay | Warehouse Service, Delivery Service | None | `OrderPrepared`, `DeliveryCreated` | BR-030, BR-031, BR-035 |
| [optimistic-concurrency-conflict.puml](optimistic-concurrency-conflict.puml) | Resolve two cancellation commands made against the same aggregate version | Order Service | `getOrder`, `requestOrderCancellation` | `OrderCancellationRequested` | BR-004, BR-009, BR-029, BR-032 |
| [external-provider-timeout-and-retry.puml](external-provider-timeout-and-retry.puml) | Isolate Map Provider timeout, retry, circuit breaker, audit, and recovery | Map Adapter Service | `geocodeAddress` | `MapLookupFailed` | BR-009, BR-018, BR-030, BR-034 |

## Recommended reading order

1. Start with Order creation and Payment authorization.
2. Continue through warehouse preparation, Delivery creation and assignment, Courier acceptance and pickup, then completion and confirmation.
3. Read Order cancellation and Payment reconciliation for distributed compensation and ambiguity.
4. Finish with the generic Kafka, optimistic-concurrency, and external-provider resilience diagrams.

Before interpreting any diagram, read the [OpenSpec entry point](../../.openspec/README.md), [architecture](../../.openspec/architecture.md), [business processes](../../.openspec/business-processes.md), [business rules](../../.openspec/business-rules.md), and [status models](../../.openspec/status-models.md).

## Notation conventions

- Actors use PlantUML `actor`; canonical services use `participant`; PostgreSQL boundaries and outbox/inbox structures use `database`; Kafka and its retry/dead-letter topics use `queue`; external providers carry the `external` stereotype.
- Solid arrows represent synchronous commands, queries, or external-provider requests. Every synchronous Delivery Management System REST call is labeled with an existing OpenAPI `operationId`.
- Double-arrow messages represent asynchronous Kafka publication, delivery, retry, dead-letter, or replay. Event labels use canonical AsyncAPI/event-catalog names and version `1.0`.
- Return arrows show HTTP status codes for Delivery Management System REST operations or provider outcomes where provider protocol details remain intentionally abstract.
- `alt` shows mutually exclusive outcomes, `opt` an optional path, `loop` bounded retry/polling, `par` independent service-local work, and `group` a named logical phase.

## Database and transaction boundaries

Every database label names tables from one service-owned PostgreSQL schema. A “local transaction” includes only that service's owned business state, History, inbox/idempotency outcome, and outbox intent where shown. No arrow allows a service to query or mutate another service's database. Cross-service consistency is eventual, and no diagram implies distributed ACID.

Tables are abbreviated only inside participant labels; PlantUML traceability comments identify the relevant exact SQL tables. Outbox publication occurs only after the owning local state commits. Inbox processing makes deduplication and the local effect durable before consumer progress advances.

## Correlation, tracing, and identity

Every ingress creates or validates Request ID and Correlation ID. Correlation ID and trace context propagate through applicable REST, provider, Kafka, History, audit, and failure paths. Request ID remains request-specific. Event ID, causation ID, aggregate ID, aggregate version, provider idempotency identity, and command idempotency key retain separate meanings.

Retries preserve the relevant stable identity. Equivalent command retries return the original outcome; mismatched idempotency payloads are conflicts. Kafka delivery remains at least once, while inbox deduplication and invariant checks prevent duplicate business effects.

## Traceability rules

Each diagram contains PlantUML comments in these forms:

```text
' OpenAPI: createOrder
' Business Rule: BR-009
' Table: order_service.orders
' Event: OrderCreated v1.0
```

The comments are machine-checkable against:

- [OpenAPI](../../api/openapi/openapi.yaml)
- [AsyncAPI](../../api/asyncapi/asyncapi.yaml)
- [event catalog](../../docs/event-catalog.md)
- [business rules](../../.openspec/business-rules.md)
- [initial SQL schema](../../database/sql/001_initial_schema.sql)
- [outbox/inbox SQL](../../database/sql/005_outbox_inbox.sql)

External provider calls are governed by [integration policy](../../.openspec/integrations.md), not represented as invented Delivery Management System OpenAPI operations.

## PlantUML validation and rendering

Validate all source files without rendering:

```text
java -jar plantuml.jar -checkonly diagrams/sequence/*.puml
```

When rendered output is separately authorized, render an individual source:

```text
java -jar plantuml.jar diagrams/sequence/order-creation-and-payment-authorization.puml
```

This stage intentionally contains no PNG or SVG files.

## Known limitations

- No API Gateway is defined, so diagrams show authenticated ingress directly to the owning service.
- Provider protocols remain abstract because exact external protocols are deliberately deferred.
- Provider callbacks are not part of current flows. Payment reconciliation shows duplicate and delayed provider facts discovered through reconciliation; it does not invent a callback endpoint.
- No terminal manual-review Payment status exists. Contradictory or unresolved results retain Payment `PENDING` and trigger Support review.
- Delivery never auto-confirms. A delayed confirmation remains `DELIVERED` and triggers reminders and Support review.
- Cancellation compensation uses Payment authorization voiding. No refund operation, event, status, or table exists in current scope.
- Retry counts, deadlines, backoff bounds, circuit thresholds, and retention periods are configuration governed by safe bounds and are not invented as numeric values.
