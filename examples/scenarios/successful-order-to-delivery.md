# Successful Order to Delivery

## Purpose

Trace the canonical successful flow from Order creation through explicit Delivery confirmation and completion.

## Preconditions

Authenticated Customer; structurally valid and serviceable Address; one or more valid OrderItems; positive fulfillment amount; eligible Courier; Payment Provider available.

## Actors and initial state

| Actors | Initial state |
|---|---|
| Customer, Warehouse Employee, Courier; Order, Payment, Warehouse, Delivery, Courier, Assignment and Notification Adapter services | New Order intent; Courier `AVAILABLE`; no Payment, preparation, Delivery, or Assignment exists for the Order |

## Step-by-step flow

| Step | HTTP operation | Kafka events | State transition | Persistence effect |
|---:|---|---|---|---|
| 1 | `createOrder` | `OrderCreated` | Order created as `CREATED`, then processing advances to `PAYMENT_PENDING` | Order, OrderItems, Address snapshot, History, idempotency record, outbox |
| 2 | None—event-driven | `PaymentAuthorizationPending`, `PaymentAuthorized` | Payment `PENDING -> AUTHORIZED`; Order `PAYMENT_PENDING -> AUTHORIZED` | Payment/History/outbox; Order projection/History |
| 3 | `startPreparation`, `completePreparation` | `OrderPreparationStarted`, `OrderPrepared` | preparation `NOT_STARTED -> PREPARING -> READY`; Order `AUTHORIZED -> PREPARING -> READY_FOR_DELIVERY` | preparation/History/outbox and owned Order updates |
| 4 | None—Delivery creation and assignment are event-driven | `DeliveryCreated`, `CourierReservationRequested`, `CourierReserved`, `CourierAssigned` | Delivery `CREATED -> ASSIGNING -> ASSIGNED`; Courier `AVAILABLE -> RESERVED`; Assignment `OFFERED` | one Delivery, reservation, one active Assignment, History/outboxes |
| 5 | `acceptAssignment`, `recordDeliveryPickup` | `AssignmentAccepted`, `DeliveryPickedUp` | Assignment `OFFERED -> ACCEPTED`; Courier `RESERVED -> BUSY`; Delivery `ASSIGNED -> ACCEPTED -> PICKED_UP`; Order `READY_FOR_DELIVERY -> OUT_FOR_DELIVERY` | versioned aggregate updates, History and outboxes |
| 6 | `recordDeliveryHandoff`, `confirmDelivery` | `DeliveryDelivered`, `DeliveryConfirmed`, `DeliveryCompleted`, `OrderCompleted` | Delivery `PICKED_UP -> DELIVERED -> CONFIRMED -> COMPLETED`; Order `OUT_FOR_DELIVERY -> DELIVERED -> COMPLETED`; Courier `BUSY -> AVAILABLE` | evidence/timestamps, History, outboxes, consumer inboxes |

## Expected outcome

Exactly one completed Order, authorized Payment, ready preparation, completed Delivery and accepted/completed Assignment lineage; confirmation is explicit and recorded once.

## Failure or alternative branches

Provider ambiguity follows the reconciliation scenario; preparation, Assignment, Delivery, and notification failures follow their canonical failure rules. Notification failure never reverses business state.

## Traceability

| Type | References |
|---|---|
| Business Rules | BR-001, BR-002, BR-007, BR-009, BR-010, BR-012, BR-014, BR-016, BR-017, BR-019, BR-020, BR-025–BR-027, BR-030, BR-031, BR-038 |
| OpenAPI | `createOrder`, `startPreparation`, `completePreparation`, `acceptAssignment`, `recordDeliveryPickup`, `recordDeliveryHandoff`, `confirmDelivery` |
| AsyncAPI | Events listed in the flow |
| Diagrams | [Order creation](../../diagrams/sequence/order-creation-and-payment-authorization.puml), [assignment](../../diagrams/sequence/delivery-creation-and-courier-assignment.puml), [completion](../../diagrams/sequence/delivery-completion-and-customer-confirmation.puml), [BPMN](../../diagrams/bpmn/README.md), [C4 Container](../../diagrams/c4/container.puml) |
| Persistence | `order_service.orders`, `order_items`, `payment_service.payments`, `warehouse_service.preparations`, `delivery_service.deliveries`, `courier_service.couriers`, `courier_reservations`, `assignment_service.assignments`, service-local History/outbox/inbox |

