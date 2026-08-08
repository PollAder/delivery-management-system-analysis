# Sequence diagram validation report

## Executive summary

The sequence set contains 10 PlantUML diagrams covering the required fulfillment, cancellation, reconciliation, messaging, concurrency, and provider-resilience scenarios. All files parse successfully with PlantUML 1.2024.8. Automated trace checks found no invalid OpenAPI operation IDs, event names, business-rule IDs, or SQL table references.

The diagrams preserve local transaction boundaries, transactional outbox/idempotent inbox behavior, at-least-once Kafka delivery, optimistic concurrency, canonical statuses, and explicit failure handling. They do not introduce an API Gateway, automatic Delivery confirmation, Payment manual-review status, refund contract, provider callback endpoint, cross-service database access, or distributed transaction.

## Quantitative summary

| Measure | Count | Method |
|---|---:|---|
| Diagrams | 10 | Required `.puml` scenarios |
| Participant declarations | 109 | Actors, services, databases, queues, workers, and external systems across all diagrams |
| REST interaction calls | 21 | Message arrows labeled with an existing OpenAPI `operationId` |
| Unique OpenAPI operations covered | 13 | Trace-comment and interaction comparison |
| Asynchronous interactions | 69 | PlantUML `->>` publication, delivery, retry, dead-letter, and replay arrows |
| Unique AsyncAPI events covered | 29 | Canonical events in trace comments |
| Database transaction markers | 46 | Messages explicitly labeled “begin local transaction” or “local transaction” |
| `alt` fragments | 30 | Mutually exclusive outcome fragments |
| `else` branches | 59 | Additional alternative arms |
| `opt` fragments | 9 | Optional paths |
| `loop` fragments | 5 | Bounded retry or polling |
| `par` fragments | 5 | Independent service-local processing |
| Unique business rules covered | 36 | Valid BR identifiers referenced in sources |
| Unique SQL tables traced | 23 | Exact persisted tables referenced by trace comments |
| Unresolved contract warnings | 1 | Provider callbacks requested by the scenario list but explicitly absent from current OpenSpec |

“Database transaction markers” count explicit labels rather than attempting to infer transactions from individual writes. The 69 asynchronous interactions include retry, dead-letter, and replay movements as well as canonical event publication and consumption.

## Diagram inventory

| Diagram | Primary outcome | Participants | Key failure coverage |
|---|---|---:|---|
| `order-creation-and-payment-authorization.puml` | Order `CREATED`; Payment definitive or recoverable result | 10 | duplicate/mismatched idempotency, decline, timeout, transient provider error |
| `warehouse-preparation.puml` | preparation `READY` or `FAILED` | 8 | duplicate event, invalid reference, retry, dead letter, authorized retry |
| `delivery-creation-and-courier-assignment.puml` | Delivery and at most one active Assignment | 15 | rejected reservation, expiry, late acceptance, assignment failure, candidate exhaustion |
| `courier-acceptance-and-pickup.puml` | Assignment `ACCEPTED`, Courier `BUSY`, Delivery `PICKED_UP` | 15 | repeated requests, stale version, wrong actor, invalid transition |
| `delivery-completion-and-customer-confirmation.puml` | Delivery and Order `COMPLETED` after explicit confirmation | 13 | delayed confirmation, duplicate, wrong actor, missing evidence, stale version, notification failure |
| `order-cancellation.puml` | eventual Order `CANCELLED` after required compensation | 14 | every supported phase, pickup race, void ambiguity, prepared package, prohibited cancellation |
| `payment-reconciliation.puml` | Payment `AUTHORIZED`, `FAILED`, or visibly unresolved `PENDING` | 10 | mismatch, repeated/delayed provider fact, timeout, retry exhaustion |
| `kafka-duplicate-processing.puml` | one business effect under at-least-once delivery | 10 | hash conflict, transient failure, poison event, retry, dead letter, replay |
| `optimistic-concurrency-conflict.puml` | first update wins; stale update refreshes | 6 | 412 precondition failure, retry or business rejection |
| `external-provider-timeout-and-retry.puml` | validated Map result or classified safe failure | 7 | timeout, backoff, circuit open, invalid Address, retry exhaustion, recovery |

## Scenario and service coverage

All six primary business processes are represented: fulfillment spans the first five diagrams; cancellation maps to BP-002; reassignment and expiry to BP-003; exception and replay behavior to BP-004; ambiguous Payment reconciliation to BP-005; and explicit Delivery confirmation to BP-006.

| Canonical service | Covered scenarios |
|---|---|
| Order Service | creation, Payment convergence, pickup convergence, completion, cancellation, reconciliation outcome, concurrency |
| Payment Service | authorization, cancellation voiding, reconciliation |
| Warehouse Service | preparation, cancellation, Kafka producer example |
| Delivery Service | creation, Assignment synchronization, pickup, confirmation/completion, cancellation, duplicate-event consumer |
| Courier Service | reservation, commitment, release/convergence |
| Assignment Service | reservation request, offer, acceptance, expiry/failure, cancellation |
| Notification Adapter Service | independent completion notifications and failure event |
| Map Adapter Service | provider timeout, retry, circuit breaker, cache/audit, recovery |

External Payment Provider, Notification Service, and Map Provider boundaries are shown where relevant. They are not treated as internal services or sources of owned business status.

## OpenAPI operation coverage

The set covers 13 valid operation IDs:

`acceptAssignment`, `completePreparation`, `confirmDelivery`, `createOrder`, `failPreparation`, `geocodeAddress`, `getOrder`, `listCouriers`, `reconcilePayment`, `recordDeliveryHandoff`, `recordDeliveryPickup`, `requestOrderCancellation`, and `startPreparation`.

Automated comparison against `api/openapi/openapi.yaml` found zero invalid referenced operation IDs. Every Delivery Management System REST arrow uses one of these names and shows an applicable HTTP result. External provider calls are labeled as external integration operations and are not falsely attributed to OpenAPI.

## AsyncAPI event coverage

The diagrams reference 29 valid version `1.0` events:

`AssignmentAccepted`, `AssignmentCancelled`, `AssignmentExpired`, `AssignmentFailed`, `CourierAssigned`, `CourierReservationRejected`, `CourierReservationRequested`, `CourierReserved`, `DeliveryCancelled`, `DeliveryCompleted`, `DeliveryConfirmed`, `DeliveryCreated`, `DeliveryDelivered`, `DeliveryPickedUp`, `MapLookupFailed`, `NotificationDeliveryFailed`, `OrderCancellationRequested`, `OrderCancelled`, `OrderCompleted`, `OrderCreated`, `OrderPreparationStarted`, `OrderPrepared`, `PaymentAuthorizationFailed`, `PaymentAuthorizationPending`, `PaymentAuthorizationVoidPending`, `PaymentAuthorizationVoided`, `PaymentAuthorized`, `WarehousePreparationCancelled`, and `WarehousePreparationFailed`.

Automated comparison with the event catalog found zero invalid event names. Retry and dead-letter labels use the exact topic patterns declared by AsyncAPI where a concrete topic is shown. No exactly-once transport claim is made.

## Business-rule coverage

The sources reference 36 valid rules. Coverage is concentrated on:

- Order validity, immutable snapshots, and idempotency: BR-009, BR-019, BR-020.
- Payment uniqueness, ambiguity, failure, voiding, and retry: BR-002, BR-003, BR-022, BR-023, BR-036.
- Preparation prerequisites and evidence: BR-001, BR-014, BR-015.
- Assignment eligibility, exclusivity, reservation, response, and expiry: BR-010–BR-013, BR-024, BR-025.
- Delivery pickup, handoff, confirmation, completion, and delay: BR-006, BR-007, BR-017, BR-026–BR-028, BR-038.
- Concurrency, events, references, failures, and notifications: BR-018, BR-029–BR-035.
- Cancellation eligibility, convergence, race, and prepared-package disposition: BR-004, BR-005, BR-032, BR-037.

Zero nonexistent BR identifiers were detected.

## Status-transition coverage

All shown status transitions are allowed by `.openspec/status-models.md`. Covered transitions include:

- Order: `CREATED -> PAYMENT_PENDING` is represented by Payment workflow initiation semantics; `PAYMENT_PENDING -> AUTHORIZED` or `PAYMENT_FAILED`; `READY_FOR_DELIVERY -> OUT_FOR_DELIVERY`; `DELIVERED -> COMPLETED`; eligible pre-terminal states to `CANCELLED`.
- Payment: `PENDING -> AUTHORIZED`, `FAILED`, or `CANCELLED`; `AUTHORIZED -> VOID_PENDING`; `VOID_PENDING -> VOIDED`.
- Preparation: `NOT_STARTED -> PREPARING`; `PREPARING -> READY`, `FAILED`, or `CANCELLED`; `FAILED -> PREPARING`.
- Delivery: `CREATED -> ASSIGNING -> ASSIGNED`; `ASSIGNED -> ACCEPTED`; `ACCEPTED -> PICKED_UP`; `PICKED_UP -> DELIVERED`; `DELIVERED -> CONFIRMED`; `CONFIRMED -> COMPLETED`; eligible states to `CANCELLED`.
- Courier: `AVAILABLE -> RESERVED -> BUSY`.
- Assignment: `OFFERED -> ACCEPTED`, `EXPIRED`, or `CANCELLED`; `ACCEPTED -> FAILED` or `CANCELLED`.

Forbidden and stale transitions explicitly produce no side effect. Delivery remains `DELIVERED` during delayed confirmation and never automatically becomes `CONFIRMED`.

## Database-table traceability

Trace comments reference 23 valid SQL tables across all eight service schemas. They include every mutated business aggregate used in the scenarios, all six relevant History families where summarized by database labels, and the idempotency, inbox, and outbox structures needed for command/event safety.

Automated comparison against the SQL `CREATE TABLE` inventory found zero missing table names. Services interact only with databases in their own schema. Kafka-to-inbox arrows represent message arrival at the consuming persistence boundary, not a producing service accessing another database.

## Failure-scenario coverage

| Failure class | Covered examples |
|---|---|
| Duplicate command | Order creation, acceptance, pickup, confirmation, cancellation, provider request |
| Duplicate/stale event | Warehouse consumption, fulfillment synchronization, generic Kafka processing |
| Optimistic concurrency | acceptance/expiry, pickup/cancellation, explicit two-client conflict |
| Business rejection | invalid transition, wrong actor, ineligible Courier, prohibited cancellation, invalid Address |
| Provider ambiguity | Payment timeout and reconciliation, late/duplicate provider result |
| Transient dependency | Payment and Map bounded retry with backoff and circuit breaking where defined |
| Permanent event failure | schema/ownership/reference validation to dead letter |
| Retry exhaustion | Kafka, Payment, Map, notification paths |
| Compensation lag | Payment void, prepared package, Assignment/Delivery cancellation, final Order convergence |
| Independent notification failure | recorded attempt and `NotificationDeliveryFailed` without business rollback |

Every diagram contains at least one `alt` or `opt` failure/recovery branch.

## PlantUML validation

PlantUML 1.2024.8 parsed all 10 source files through `-syntax`. Results:

- Valid sequence diagrams: 10.
- Syntax errors: 0.
- Duplicate participant aliases within a file: 0.
- Missing declared participant aliases in interactions: 0.
- Rendered PNG/SVG artifacts: 0.

## Link and filename validation

All relative links in `README.md` and this report resolve. The 10 filenames use lowercase kebab case and the required `.puml` suffix. No file exists outside the permitted `diagrams/sequence` path.

## Files created

- `diagrams/sequence/order-creation-and-payment-authorization.puml`
- `diagrams/sequence/warehouse-preparation.puml`
- `diagrams/sequence/delivery-creation-and-courier-assignment.puml`
- `diagrams/sequence/courier-acceptance-and-pickup.puml`
- `diagrams/sequence/delivery-completion-and-customer-confirmation.puml`
- `diagrams/sequence/order-cancellation.puml`
- `diagrams/sequence/payment-reconciliation.puml`
- `diagrams/sequence/kafka-duplicate-processing.puml`
- `diagrams/sequence/optimistic-concurrency-conflict.puml`
- `diagrams/sequence/external-provider-timeout-and-retry.puml`
- `diagrams/sequence/README.md`
- `diagrams/sequence/SEQUENCE_REPORT.md`

## Files modified

None. OpenSpec, OpenAPI, AsyncAPI, SQL, ERDs, and other existing artifacts were not modified.

## Warnings

- The requested duplicate/delayed provider callback branches cannot be modeled as callbacks because OpenSpec explicitly states that callbacks are not assumed in current flows. `payment-reconciliation.puml` instead shows duplicate and delayed provider facts detected through the defined query/reconciliation behavior.
- No API Gateway participant appears because none is defined.
- No automatic confirmation, refund contract, or terminal manual-review Payment status appears because none is defined.
- External provider calls have no Delivery Management System `operationId`; they remain explicitly labeled external integration operations.

## Remaining risks

- Exact retry counts, deadlines, circuit thresholds, operational alert thresholds, and retention periods remain deployment decisions and could materially affect runtime timing.
- Choreography may expose temporary divergence that diagrams compress spatially; production observability and reconciliation remain mandatory.
- Future provider callback adoption requires an ADR, security design, API/event contract, and updated sequence set.
- Future OpenAPI, AsyncAPI, status, or SQL evolution can make these derived diagrams stale unless trace validation runs in the delivery pipeline.

## Recommended controls

1. Run PlantUML parsing and operation/event/rule/table reference validation in CI.
2. Review affected diagrams whenever OpenSpec, OpenAPI, AsyncAPI, or SQL changes.
3. Reject any diagram change that introduces cross-service database access, an unowned event, an invalid transition, or an implied distributed transaction.
