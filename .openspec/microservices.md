# Microservices

## Purpose
Specify each service's responsibilities, ownership, interactions, and dependencies.

## Scope
Logical services required by current scope; endpoint and payload specifications are intentionally excluded.

## Assumptions
- Canonical events follow [messaging-guidelines.md](messaging-guidelines.md).
- “Consumes” and “produces” list business event families, not topic specifications.

## Service Catalog
| Service | Responsibilities and owned information | Consumes | Produces | REST interactions and dependencies |
|---|---|---|---|---|
| Order Service | Validate order intent; own Customer, Address, Order, OrderItem and their History; coordinate overall Order status and cancellation convergence. | PaymentAuthorized, PaymentAuthorizationFailed, OrderPreparationStarted, OrderPrepared, WarehousePreparationFailed, DeliveryPickedUp, DeliveryDelivered, DeliveryFailed, DeliveryCompleted, PaymentAuthorizationVoided, WarehousePreparationCancelled, DeliveryCancelled | OrderCreated, OrderCancellationRequested, OrderCancelled, OrderCompleted | Customer and Support commands/queries; relies asynchronously on Payment, Warehouse, and Delivery services. |
| Payment Service | Own Payment and its History; request, reconcile, and void authorization; prevent duplicate authorization. | OrderCreated, OrderCancellationRequested | PaymentAuthorizationPending, PaymentAuthorized, PaymentAuthorizationFailed, PaymentAuthorizationVoidPending, PaymentAuthorizationVoided | Calls Payment Provider; exposes Support payment query and controlled retry/reconciliation operations. |
| Warehouse Service | Own warehouse preparation state and its History; enforce Warehouse Employee actions and preparation checks. | PaymentAuthorized, OrderCancellationRequested | OrderPreparationStarted, OrderPrepared, WarehousePreparationFailed, WarehousePreparationCancelled | Warehouse Employee commands/queries; depends only on Order identifiers and immutable fulfillment snapshot received through events or an explicit Order Service read. |
| Delivery Service | Own Delivery and Delivery History; create and advance delivery work; enforce pickup, handoff, confirmation, failure, and cancellation. | OrderPrepared, CourierAssigned, AssignmentAccepted, AssignmentDeclined, AssignmentExpired, AssignmentFailed, AssignmentCancelled, OrderCancellationRequested | DeliveryCreated, DeliveryPickedUp, DeliveryDelivered, DeliveryConfirmed, DeliveryCompleted, DeliveryFailed, DeliveryCancelled | Customer, Courier, and Support commands/queries; calls Map Adapter Service only for location operations that require an immediate result. |
| Courier Service | Own Courier and Courier History; manage eligibility, availability, reservation, and commitment. | CourierReservationRequested, AssignmentAccepted, AssignmentDeclined, AssignmentExpired, AssignmentFailed, AssignmentCancelled, DeliveryCompleted, DeliveryFailed, DeliveryCancelled | CourierAvailabilityChanged, CourierReserved, CourierReservationRejected | Courier self-service and authorized administration; does not expose database state to Assignment Service. |
| Assignment Service | Own Assignment and Assignment History; select eligible Couriers; manage offer, acceptance, decline, expiry, failure, and reassignment. | DeliveryCreated, CourierAvailabilityChanged, CourierReserved, CourierReservationRejected, OrderCancellationRequested | CourierReservationRequested, CourierAssigned, AssignmentAccepted, AssignmentDeclined, AssignmentExpired, AssignmentFailed, AssignmentCancelled | Courier offer commands/queries; calls Courier Service only for authoritative candidate queries when event projections are insufficient and Map Adapter Service for immediate route estimates. |
| Notification Adapter Service | Translate business events into notification requests and track attempts. | PaymentAuthorizationFailed, OrderPrepared, CourierAssigned, DeliveryDelivered, DeliveryConfirmed, DeliveryCompleted, DeliveryFailed, OrderCancelled, OrderCompleted | NotificationDeliveryFailed | Calls Notification Service; never owns business status. |
| Map Adapter Service | Isolate provider protocol; geocode and estimate routes; cache safe results. | None required | MapLookupFailed when operationally material | Called by Delivery and Assignment services; calls Map Provider. |

## Kafka Interaction Rules
Services publish only facts they own. Consumers must tolerate duplicates, out-of-order events where ordering is not guaranteed, and additive compatible fields. Event loops and using Kafka as a shared database are forbidden.

`DeliveryCreated` is the sole initial trigger for Assignment Service to start assignment for a new Delivery. `CourierAssigned` means Assignment Service has created an `OFFERED` Assignment after confirmed reservation; it does not mean acceptance. `AssignmentAccepted` means the offered Courier committed before expiry. `DeliveryDelivered`, `DeliveryConfirmed`, and `DeliveryCompleted` are separate facts and must not be collapsed. Event names listed in the service catalog are canonical; introducing another domain event requires assigning exactly one producing owner and documenting every required consumer in this file.

## Service Ownership Rules
Each service has one accountable team even if the portfolio uses a single development team. The accountable team owns runtime operation, database migrations, event and REST contracts, security controls, dashboards, alerts, runbooks, and service-local History. Adapter services own provider isolation and delivery attempts but never infer or mutate core business status. No service may produce a domain event claiming a state transition owned by another service.

## Dependency Constraints
- Order Service never calls Payment, Warehouse, or Delivery Service synchronously to advance the fulfillment workflow.
- Assignment Service may synchronously query Courier Service and Map Adapter Service, but those dependencies must have deadlines and degraded behavior; neither may call Assignment Service synchronously in the same request path.
- Notification Adapter Service consumes facts and never lies on a critical business transaction path.
- Map Adapter Service is not a source of business truth; provider-derived data includes source and freshness metadata.

## Related Documents
[architecture.md](architecture.md), [domain-model.md](domain-model.md), [integrations.md](integrations.md), [messaging-guidelines.md](messaging-guidelines.md).
