# Microservices

## Purpose

Provide a reviewer-friendly catalog of the eight canonical service boundaries. Detailed ownership and dependency rules remain in [OpenSpec](../.openspec/microservices.md).

## Service Catalog

| Service | Responsibility and owned records | Persistence | REST responsibility | Events produced | Events consumed / dependencies |
|---|---|---|---|---|---|
| Order Service | Validate intent; own Customer, Address, Order, OrderItem, and Order History; coordinate overall Order status and cancellation convergence | `order_service` | Customer/Address/Order queries, creation, Address change, cancellation | `OrderCreated`, `OrderCancellationRequested`, `OrderCancelled`, `OrderCompleted` | Payment, preparation, and Delivery milestone/cancellation events; upstream commerce channel |
| Payment Service | Own Payment and History; authorize, reconcile, and void without duplicate authorization | `payment_service` | Payment queries and controlled reconciliation | `PaymentAuthorizationPending`, `PaymentAuthorized`, `PaymentAuthorizationFailed`, `PaymentAuthorizationVoidPending`, `PaymentAuthorizationVoided` | `OrderCreated`, `OrderCancellationRequested`; Payment Provider |
| Warehouse Service | Own preparation and History; enforce Warehouse Employee checks | `warehouse_service` | preparation queries, start, complete, fail | `OrderPreparationStarted`, `OrderPrepared`, `WarehousePreparationFailed`, `WarehousePreparationCancelled` | `PaymentAuthorized`, `OrderCancellationRequested` |
| Delivery Service | Own Delivery and History; create and advance pickup, handoff, confirmation, failure, cancellation | `delivery_service` | Delivery queries, pickup, handoff, confirmation, failure | `DeliveryCreated`, `DeliveryPickedUp`, `DeliveryDelivered`, `DeliveryConfirmed`, `DeliveryCompleted`, `DeliveryFailed`, `DeliveryCancelled` | `OrderPrepared`; Assignment lifecycle events; cancellation; Map Adapter Service |
| Courier Service | Own Courier, reservation, and History; manage eligibility, availability, reservation, commitment | `courier_service` | Courier queries and availability change | `CourierAvailabilityChanged`, `CourierReserved`, `CourierReservationRejected` | reservation requests; Assignment and Delivery terminal events |
| Assignment Service | Own Assignment and History; select, reserve, offer, accept, decline, expire, fail, and reassign | `assignment_service` | Assignment queries, acceptance, decline | `CourierReservationRequested`, `CourierAssigned`, `AssignmentAccepted`, `AssignmentDeclined`, `AssignmentExpired`, `AssignmentFailed`, `AssignmentCancelled` | `DeliveryCreated`, Courier availability/reservation facts, cancellation; Courier and Map Adapter REST |
| Notification Adapter Service | Translate business events into provider requests and own notification attempts | `notification_adapter_service` | attempt queries and controlled retry | `NotificationDeliveryFailed` | Payment failure, readiness, Assignment, Delivery, cancellation, and completion facts; Notification Service |
| Map Adapter Service | Isolate Map Provider protocol, geocode, estimate routes, and cache safe results | `map_adapter_service` | geocoding and route estimates | `MapLookupFailed` | No required Kafka event; called by Delivery/Assignment services; Map Provider |

Every schema also contains service-local `idempotency_records`, `outbox_events`, and `inbox_events`. No service reads or writes another service's schema.

## Dependency Rules

- Order Service advances fulfillment from owned events, not synchronous calls to Payment, Warehouse, or Delivery Service.
- Assignment Service may synchronously query Courier Service and Map Adapter Service with deadlines and degraded behavior; the reverse call path must not create a synchronous cycle.
- Notification Adapter Service is never on a critical business transaction path.
- Map Adapter Service supplies provider-derived advisory data, not business truth.
- Every event has exactly one producing owner; consumers validate current state before applying an effect.

## Navigation

[C4 Container](../diagrams/c4/container.puml) · [OpenAPI report](../api/openapi/OPENAPI_REPORT.md) · [Event catalog](event-catalog.md) · [Database design](database-design.md)

