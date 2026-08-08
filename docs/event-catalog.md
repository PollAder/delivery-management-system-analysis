# Event Catalog

## Purpose

Provide a navigable catalog of every canonical Kafka event defined by OpenSpec without duplicating the full schemas in AsyncAPI.

## Scope

This catalog covers event ownership, consumers, topics, triggers, traceability, retry behavior, idempotency, and links to the authoritative contract and synthetic examples.

## Assumptions

- The [AsyncAPI contract](../api/asyncapi/asyncapi.yaml) is derived from OpenSpec and contains the normative message schemas.
- Kafka delivery is at least once; a duplicate message may be observed.
- The producer owns event meaning. Consumers may apply an owned state transition only when their current state and Business Rules permit it.
- All version 1 events use the source aggregate identifier as both `aggregateId` and `partitionKey`.

## Summary Matrix

| Event | Producer | Consumers | Topic | Aggregate | Version |
|---|---|---|---|---|---|
| `OrderCreated` | Order Service | Payment Service | `dms.order-management.order-events.v1` | Order | 1.0 |
| `OrderCancellationRequested` | Order Service | Payment Service<br>Warehouse Service<br>Delivery Service<br>Assignment Service | `dms.order-management.order-events.v1` | Order | 1.0 |
| `OrderCancelled` | Order Service | Notification Adapter Service | `dms.order-management.order-events.v1` | Order | 1.0 |
| `OrderCompleted` | Order Service | Notification Adapter Service | `dms.order-management.order-events.v1` | Order | 1.0 |
| `PaymentAuthorizationPending` | Payment Service | No required consumer | `dms.payment-management.payment-events.v1` | Payment | 1.0 |
| `PaymentAuthorized` | Payment Service | Order Service<br>Warehouse Service | `dms.payment-management.payment-events.v1` | Payment | 1.0 |
| `PaymentAuthorizationFailed` | Payment Service | Order Service<br>Notification Adapter Service | `dms.payment-management.payment-events.v1` | Payment | 1.0 |
| `PaymentAuthorizationVoidPending` | Payment Service | No required consumer | `dms.payment-management.payment-events.v1` | Payment | 1.0 |
| `PaymentAuthorizationVoided` | Payment Service | Order Service | `dms.payment-management.payment-events.v1` | Payment | 1.0 |
| `OrderPreparationStarted` | Warehouse Service | Order Service | `dms.warehouse-management.warehouse-events.v1` | Preparation | 1.0 |
| `OrderPrepared` | Warehouse Service | Order Service<br>Delivery Service<br>Notification Adapter Service | `dms.warehouse-management.warehouse-events.v1` | Preparation | 1.0 |
| `WarehousePreparationFailed` | Warehouse Service | Order Service | `dms.warehouse-management.warehouse-events.v1` | Preparation | 1.0 |
| `WarehousePreparationCancelled` | Warehouse Service | Order Service | `dms.warehouse-management.warehouse-events.v1` | Preparation | 1.0 |
| `DeliveryCreated` | Delivery Service | Assignment Service | `dms.delivery-management.delivery-events.v1` | Delivery | 1.0 |
| `DeliveryPickedUp` | Delivery Service | Order Service | `dms.delivery-management.delivery-events.v1` | Delivery | 1.0 |
| `DeliveryDelivered` | Delivery Service | Order Service<br>Notification Adapter Service | `dms.delivery-management.delivery-events.v1` | Delivery | 1.0 |
| `DeliveryConfirmed` | Delivery Service | Notification Adapter Service | `dms.delivery-management.delivery-events.v1` | Delivery | 1.0 |
| `DeliveryCompleted` | Delivery Service | Order Service<br>Courier Service<br>Notification Adapter Service | `dms.delivery-management.delivery-events.v1` | Delivery | 1.0 |
| `DeliveryFailed` | Delivery Service | Order Service<br>Courier Service<br>Notification Adapter Service | `dms.delivery-management.delivery-events.v1` | Delivery | 1.0 |
| `DeliveryCancelled` | Delivery Service | Order Service<br>Courier Service | `dms.delivery-management.delivery-events.v1` | Delivery | 1.0 |
| `CourierAvailabilityChanged` | Courier Service | Assignment Service | `dms.courier-management.courier-events.v1` | Courier | 1.0 |
| `CourierReserved` | Courier Service | Assignment Service | `dms.courier-management.courier-events.v1` | Courier | 1.0 |
| `CourierReservationRejected` | Courier Service | Assignment Service | `dms.courier-management.courier-events.v1` | Courier | 1.0 |
| `CourierReservationRequested` | Assignment Service | Courier Service | `dms.assignment-management.assignment-events.v1` | Assignment | 1.0 |
| `CourierAssigned` | Assignment Service | Delivery Service<br>Notification Adapter Service | `dms.assignment-management.assignment-events.v1` | Assignment | 1.0 |
| `AssignmentAccepted` | Assignment Service | Delivery Service<br>Courier Service | `dms.assignment-management.assignment-events.v1` | Assignment | 1.0 |
| `AssignmentDeclined` | Assignment Service | Delivery Service<br>Courier Service | `dms.assignment-management.assignment-events.v1` | Assignment | 1.0 |
| `AssignmentExpired` | Assignment Service | Delivery Service<br>Courier Service | `dms.assignment-management.assignment-events.v1` | Assignment | 1.0 |
| `AssignmentFailed` | Assignment Service | Delivery Service<br>Courier Service | `dms.assignment-management.assignment-events.v1` | Assignment | 1.0 |
| `AssignmentCancelled` | Assignment Service | Delivery Service<br>Courier Service | `dms.assignment-management.assignment-events.v1` | Assignment | 1.0 |
| `NotificationDeliveryFailed` | Notification Adapter Service | No required consumer | `dms.notification-integration.notification-events.v1` | NotificationAttempt | 1.0 |
| `MapLookupFailed` | Map Adapter Service | No required consumer | `dms.map-integration.map-events.v1` | MapLookup | 1.0 |

## Delivery, Recovery, and Security Policy

- **Delivery:** at least once. Consumers make the business effect and deduplication record durable before advancing progress.
- **Idempotency:** `eventId` deduplicates delivery; aggregate version and current-state checks remain mandatory.
- **Ordering:** Kafka partitions by `aggregateId`. Per-aggregate order is preserved within the base topic; no global ordering is assumed.
- **Retry:** transient consumer failures use the context retry topic with bounded exponential backoff and jitter. Validation, schema incompatibility, impossible ownership, and permanent Business Rule failures are not blindly retried.
- **Dead letter:** retry exhaustion or poison messages go to the context dead-letter topic with original topic, partition, offset, failure classification, and sanitized diagnostics retained by operations.
- **Replay:** replay is authorized, audited, rate-bounded, and idempotent. External side effects require idempotency or reconciliation.
- **Compatibility:** additive compatible changes remain within version 1. Breaking semantic or structural changes require a new major topic/schema version and migration window.
- **Retention:** exact durations remain deployment decisions; retention must cover maximum outage, replay, investigation, and privacy constraints.
- **Security:** Kafka uses workload authentication, encrypted transport, least-privilege producer/consumer topic access, audited administration, and data minimization. Examples contain synthetic identifiers and no credentials or direct personal data.

## Order Management

### OrderCreated

- **Version:** 1.0
- **Business meaning:** Order created and accepted for asynchronous fulfillment.
- **Producer/owner:** Order Service
- **Consumers:** Payment Service
- **Source aggregate:** Order
- **Trigger:** Order created and accepted for asynchronous fulfillment.
- **Kafka topic:** `dms.order-management.order-events.v1`
- **Partition key:** `aggregateId` for the Order
- **Important payload fields:** `orderId`, `fulfillmentAmount`, `status`
- **Related Business Rules:** [BR-019](../.openspec/business-rules.md), [BR-020](../.openspec/business-rules.md), [BR-030](../.openspec/business-rules.md)
- **Related status:** CREATED
- **Retry behavior:** transient consumer failure uses `dms.order-management.order-events.retry.v1`; exhausted or poison processing uses `dms.order-management.order-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.OrderCreated`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`order-created.v1.json`](../examples/events/order-created.v1.json)

### OrderCancellationRequested

- **Version:** 1.0
- **Business meaning:** Cancellation intent durably accepted for distributed convergence.
- **Producer/owner:** Order Service
- **Consumers:** Payment Service, Warehouse Service, Delivery Service, Assignment Service
- **Source aggregate:** Order
- **Trigger:** Cancellation intent durably accepted for distributed convergence.
- **Kafka topic:** `dms.order-management.order-events.v1`
- **Partition key:** `aggregateId` for the Order
- **Important payload fields:** `orderId`, `requestedAt`
- **Related Business Rules:** [BR-004](../.openspec/business-rules.md), [BR-005](../.openspec/business-rules.md), [BR-023](../.openspec/business-rules.md), [BR-032](../.openspec/business-rules.md), [BR-037](../.openspec/business-rules.md)
- **Related status:** cancellation intent accepted
- **Retry behavior:** transient consumer failure uses `dms.order-management.order-events.retry.v1`; exhausted or poison processing uses `dms.order-management.order-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.OrderCancellationRequested`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`order-cancellation-requested.v1.json`](../examples/events/order-cancellation-requested.v1.json)

### OrderCancelled

- **Version:** 1.0
- **Business meaning:** Order reached the terminal CANCELLED status after required convergence.
- **Producer/owner:** Order Service
- **Consumers:** Notification Adapter Service
- **Source aggregate:** Order
- **Trigger:** Order reached the terminal CANCELLED status after required convergence.
- **Kafka topic:** `dms.order-management.order-events.v1`
- **Partition key:** `aggregateId` for the Order
- **Important payload fields:** `orderId`, `status`
- **Related Business Rules:** [BR-005](../.openspec/business-rules.md), [BR-023](../.openspec/business-rules.md), [BR-037](../.openspec/business-rules.md)
- **Related status:** CANCELLED
- **Retry behavior:** transient consumer failure uses `dms.order-management.order-events.retry.v1`; exhausted or poison processing uses `dms.order-management.order-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.OrderCancelled`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`order-cancelled.v1.json`](../examples/events/order-cancelled.v1.json)

### OrderCompleted

- **Version:** 1.0
- **Business meaning:** Order reached terminal COMPLETED after Delivery completion.
- **Producer/owner:** Order Service
- **Consumers:** Notification Adapter Service
- **Source aggregate:** Order
- **Trigger:** Order reached terminal COMPLETED after Delivery completion.
- **Kafka topic:** `dms.order-management.order-events.v1`
- **Partition key:** `aggregateId` for the Order
- **Important payload fields:** `orderId`, `status`
- **Related Business Rules:** [BR-017](../.openspec/business-rules.md), [BR-038](../.openspec/business-rules.md)
- **Related status:** COMPLETED
- **Retry behavior:** transient consumer failure uses `dms.order-management.order-events.retry.v1`; exhausted or poison processing uses `dms.order-management.order-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.OrderCompleted`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`order-completed.v1.json`](../examples/events/order-completed.v1.json)

## Payment Management

### PaymentAuthorizationPending

- **Version:** 1.0
- **Business meaning:** Payment authorization is pending or ambiguous and may require reconciliation.
- **Producer/owner:** Payment Service
- **Consumers:** No required Kafka consumer in the current service catalog; the fact remains operationally observable.
- **Source aggregate:** Payment
- **Trigger:** Payment authorization is pending or ambiguous and may require reconciliation.
- **Kafka topic:** `dms.payment-management.payment-events.v1`
- **Partition key:** `aggregateId` for the Payment
- **Important payload fields:** `paymentId`, `orderId`, `status`
- **Related Business Rules:** [BR-002](../.openspec/business-rules.md), [BR-022](../.openspec/business-rules.md)
- **Related status:** PENDING
- **Retry behavior:** transient consumer failure uses `dms.payment-management.payment-events.retry.v1`; exhausted or poison processing uses `dms.payment-management.payment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.PaymentAuthorizationPending`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`payment-authorization-pending.v1.json`](../examples/events/payment-authorization-pending.v1.json)

### PaymentAuthorized

- **Version:** 1.0
- **Business meaning:** Payment Provider definitively authorized the fulfillment amount.
- **Producer/owner:** Payment Service
- **Consumers:** Order Service, Warehouse Service
- **Source aggregate:** Payment
- **Trigger:** Payment Provider definitively authorized the fulfillment amount.
- **Kafka topic:** `dms.payment-management.payment-events.v1`
- **Partition key:** `aggregateId` for the Payment
- **Important payload fields:** `paymentId`, `orderId`, `fulfillmentAmount`, `status`
- **Related Business Rules:** [BR-001](../.openspec/business-rules.md), [BR-002](../.openspec/business-rules.md)
- **Related status:** AUTHORIZED
- **Retry behavior:** transient consumer failure uses `dms.payment-management.payment-events.retry.v1`; exhausted or poison processing uses `dms.payment-management.payment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.PaymentAuthorized`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`payment-authorized.v1.json`](../examples/events/payment-authorized.v1.json)

### PaymentAuthorizationFailed

- **Version:** 1.0
- **Business meaning:** Payment Provider definitively rejected or permanently failed authorization.
- **Producer/owner:** Payment Service
- **Consumers:** Order Service, Notification Adapter Service
- **Source aggregate:** Payment
- **Trigger:** Payment Provider definitively rejected or permanently failed authorization.
- **Kafka topic:** `dms.payment-management.payment-events.v1`
- **Partition key:** `aggregateId` for the Payment
- **Important payload fields:** `paymentId`, `orderId`, `status`, `failureReasonCategory`
- **Related Business Rules:** [BR-003](../.openspec/business-rules.md), [BR-034](../.openspec/business-rules.md)
- **Related status:** FAILED
- **Retry behavior:** transient consumer failure uses `dms.payment-management.payment-events.retry.v1`; exhausted or poison processing uses `dms.payment-management.payment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.PaymentAuthorizationFailed`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`payment-authorization-failed.v1.json`](../examples/events/payment-authorization-failed.v1.json)

### PaymentAuthorizationVoidPending

- **Version:** 1.0
- **Business meaning:** Authorization void is pending a definitive Payment Provider result.
- **Producer/owner:** Payment Service
- **Consumers:** No required Kafka consumer in the current service catalog; the fact remains operationally observable.
- **Source aggregate:** Payment
- **Trigger:** Authorization void is pending a definitive Payment Provider result.
- **Kafka topic:** `dms.payment-management.payment-events.v1`
- **Partition key:** `aggregateId` for the Payment
- **Important payload fields:** `paymentId`, `orderId`, `status`
- **Related Business Rules:** [BR-023](../.openspec/business-rules.md)
- **Related status:** VOID_PENDING
- **Retry behavior:** transient consumer failure uses `dms.payment-management.payment-events.retry.v1`; exhausted or poison processing uses `dms.payment-management.payment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.PaymentAuthorizationVoidPending`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`payment-authorization-void-pending.v1.json`](../examples/events/payment-authorization-void-pending.v1.json)

### PaymentAuthorizationVoided

- **Version:** 1.0
- **Business meaning:** Payment Provider definitively released the authorization.
- **Producer/owner:** Payment Service
- **Consumers:** Order Service
- **Source aggregate:** Payment
- **Trigger:** Payment Provider definitively released the authorization.
- **Kafka topic:** `dms.payment-management.payment-events.v1`
- **Partition key:** `aggregateId` for the Payment
- **Important payload fields:** `paymentId`, `orderId`, `status`
- **Related Business Rules:** [BR-023](../.openspec/business-rules.md)
- **Related status:** VOIDED
- **Retry behavior:** transient consumer failure uses `dms.payment-management.payment-events.retry.v1`; exhausted or poison processing uses `dms.payment-management.payment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.PaymentAuthorizationVoided`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`payment-authorization-voided.v1.json`](../examples/events/payment-authorization-voided.v1.json)

## Warehouse Management

### OrderPreparationStarted

- **Version:** 1.0
- **Business meaning:** Warehouse preparation started for an authorized Order.
- **Producer/owner:** Warehouse Service
- **Consumers:** Order Service
- **Source aggregate:** Preparation
- **Trigger:** Warehouse preparation started for an authorized Order.
- **Kafka topic:** `dms.warehouse-management.warehouse-events.v1`
- **Partition key:** `aggregateId` for the Preparation
- **Important payload fields:** `preparationId`, `orderId`, `status`
- **Related Business Rules:** [BR-001](../.openspec/business-rules.md), [BR-014](../.openspec/business-rules.md)
- **Related status:** PREPARING
- **Retry behavior:** transient consumer failure uses `dms.warehouse-management.warehouse-events.retry.v1`; exhausted or poison processing uses `dms.warehouse-management.warehouse-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.OrderPreparationStarted`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`order-preparation-started.v1.json`](../examples/events/order-preparation-started.v1.json)

### OrderPrepared

- **Version:** 1.0
- **Business meaning:** All OrderItems and packaging checks completed and preparation is READY.
- **Producer/owner:** Warehouse Service
- **Consumers:** Order Service, Delivery Service, Notification Adapter Service
- **Source aggregate:** Preparation
- **Trigger:** All OrderItems and packaging checks completed and preparation is READY.
- **Kafka topic:** `dms.warehouse-management.warehouse-events.v1`
- **Partition key:** `aggregateId` for the Preparation
- **Important payload fields:** `preparationId`, `orderId`, `status`
- **Related Business Rules:** [BR-014](../.openspec/business-rules.md), [BR-016](../.openspec/business-rules.md)
- **Related status:** READY
- **Retry behavior:** transient consumer failure uses `dms.warehouse-management.warehouse-events.retry.v1`; exhausted or poison processing uses `dms.warehouse-management.warehouse-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.OrderPrepared`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`order-prepared.v1.json`](../examples/events/order-prepared.v1.json)

### WarehousePreparationFailed

- **Version:** 1.0
- **Business meaning:** Warehouse preparation stopped with an allow-listed failure reason.
- **Producer/owner:** Warehouse Service
- **Consumers:** Order Service
- **Source aggregate:** Preparation
- **Trigger:** Warehouse preparation stopped with an allow-listed failure reason.
- **Kafka topic:** `dms.warehouse-management.warehouse-events.v1`
- **Partition key:** `aggregateId` for the Preparation
- **Important payload fields:** `preparationId`, `orderId`, `status`, `failureReasonCategory`
- **Related Business Rules:** [BR-015](../.openspec/business-rules.md), [BR-034](../.openspec/business-rules.md), [BR-036](../.openspec/business-rules.md)
- **Related status:** FAILED
- **Retry behavior:** transient consumer failure uses `dms.warehouse-management.warehouse-events.retry.v1`; exhausted or poison processing uses `dms.warehouse-management.warehouse-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.WarehousePreparationFailed`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`warehouse-preparation-failed.v1.json`](../examples/events/warehouse-preparation-failed.v1.json)

### WarehousePreparationCancelled

- **Version:** 1.0
- **Business meaning:** Eligible warehouse preparation work was cancelled.
- **Producer/owner:** Warehouse Service
- **Consumers:** Order Service
- **Source aggregate:** Preparation
- **Trigger:** Eligible warehouse preparation work was cancelled.
- **Kafka topic:** `dms.warehouse-management.warehouse-events.v1`
- **Partition key:** `aggregateId` for the Preparation
- **Important payload fields:** `preparationId`, `orderId`, `status`
- **Related Business Rules:** [BR-005](../.openspec/business-rules.md), [BR-037](../.openspec/business-rules.md)
- **Related status:** CANCELLED
- **Retry behavior:** transient consumer failure uses `dms.warehouse-management.warehouse-events.retry.v1`; exhausted or poison processing uses `dms.warehouse-management.warehouse-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.WarehousePreparationCancelled`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`warehouse-preparation-cancelled.v1.json`](../examples/events/warehouse-preparation-cancelled.v1.json)

## Delivery Management

### DeliveryCreated

- **Version:** 1.0
- **Business meaning:** Exactly one Delivery was created for a prepared Order.
- **Producer/owner:** Delivery Service
- **Consumers:** Assignment Service
- **Source aggregate:** Delivery
- **Trigger:** Exactly one Delivery was created for a prepared Order.
- **Kafka topic:** `dms.delivery-management.delivery-events.v1`
- **Partition key:** `aggregateId` for the Delivery
- **Important payload fields:** `deliveryId`, `orderId`, `status`
- **Related Business Rules:** [BR-016](../.openspec/business-rules.md), [BR-030](../.openspec/business-rules.md)
- **Related status:** CREATED
- **Retry behavior:** transient consumer failure uses `dms.delivery-management.delivery-events.retry.v1`; exhausted or poison processing uses `dms.delivery-management.delivery-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.DeliveryCreated`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`delivery-created.v1.json`](../examples/events/delivery-created.v1.json)

### DeliveryPickedUp

- **Version:** 1.0
- **Business meaning:** Committed Courier received custody of the prepared Order.
- **Producer/owner:** Delivery Service
- **Consumers:** Order Service
- **Source aggregate:** Delivery
- **Trigger:** Committed Courier received custody of the prepared Order.
- **Kafka topic:** `dms.delivery-management.delivery-events.v1`
- **Partition key:** `aggregateId` for the Delivery
- **Important payload fields:** `deliveryId`, `orderId`, `assignmentId`, `status`
- **Related Business Rules:** [BR-026](../.openspec/business-rules.md), [BR-032](../.openspec/business-rules.md)
- **Related status:** PICKED_UP
- **Retry behavior:** transient consumer failure uses `dms.delivery-management.delivery-events.retry.v1`; exhausted or poison processing uses `dms.delivery-management.delivery-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.DeliveryPickedUp`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`delivery-picked-up.v1.json`](../examples/events/delivery-picked-up.v1.json)

### DeliveryDelivered

- **Version:** 1.0
- **Business meaning:** Committed Courier recorded handoff without Customer confirmation.
- **Producer/owner:** Delivery Service
- **Consumers:** Order Service, Notification Adapter Service
- **Source aggregate:** Delivery
- **Trigger:** Committed Courier recorded handoff without Customer confirmation.
- **Kafka topic:** `dms.delivery-management.delivery-events.v1`
- **Partition key:** `aggregateId` for the Delivery
- **Important payload fields:** `deliveryId`, `orderId`, `assignmentId`, `status`, `evidenceReference`
- **Related Business Rules:** [BR-027](../.openspec/business-rules.md), [BR-028](../.openspec/business-rules.md)
- **Related status:** DELIVERED
- **Retry behavior:** transient consumer failure uses `dms.delivery-management.delivery-events.retry.v1`; exhausted or poison processing uses `dms.delivery-management.delivery-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.DeliveryDelivered`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`delivery-delivered.v1.json`](../examples/events/delivery-delivered.v1.json)

### DeliveryConfirmed

- **Version:** 1.0
- **Business meaning:** Owning Customer or authorized Support Operator confirmed receipt.
- **Producer/owner:** Delivery Service
- **Consumers:** Notification Adapter Service
- **Source aggregate:** Delivery
- **Trigger:** Owning Customer or authorized Support Operator confirmed receipt.
- **Kafka topic:** `dms.delivery-management.delivery-events.v1`
- **Partition key:** `aggregateId` for the Delivery
- **Important payload fields:** `deliveryId`, `orderId`, `status`, `evidenceReference`
- **Related Business Rules:** [BR-006](../.openspec/business-rules.md), [BR-007](../.openspec/business-rules.md), [BR-038](../.openspec/business-rules.md)
- **Related status:** CONFIRMED
- **Retry behavior:** transient consumer failure uses `dms.delivery-management.delivery-events.retry.v1`; exhausted or poison processing uses `dms.delivery-management.delivery-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.DeliveryConfirmed`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`delivery-confirmed.v1.json`](../examples/events/delivery-confirmed.v1.json)

### DeliveryCompleted

- **Version:** 1.0
- **Business meaning:** Delivery closed successfully after confirmation.
- **Producer/owner:** Delivery Service
- **Consumers:** Order Service, Courier Service, Notification Adapter Service
- **Source aggregate:** Delivery
- **Trigger:** Delivery closed successfully after confirmation.
- **Kafka topic:** `dms.delivery-management.delivery-events.v1`
- **Partition key:** `aggregateId` for the Delivery
- **Important payload fields:** `deliveryId`, `orderId`, `assignmentId`, `status`
- **Related Business Rules:** [BR-017](../.openspec/business-rules.md), [BR-038](../.openspec/business-rules.md)
- **Related status:** COMPLETED
- **Retry behavior:** transient consumer failure uses `dms.delivery-management.delivery-events.retry.v1`; exhausted or poison processing uses `dms.delivery-management.delivery-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.DeliveryCompleted`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`delivery-completed.v1.json`](../examples/events/delivery-completed.v1.json)

### DeliveryFailed

- **Version:** 1.0
- **Business meaning:** Delivery could not continue normally and entered FAILED.
- **Producer/owner:** Delivery Service
- **Consumers:** Order Service, Courier Service, Notification Adapter Service
- **Source aggregate:** Delivery
- **Trigger:** Delivery could not continue normally and entered FAILED.
- **Kafka topic:** `dms.delivery-management.delivery-events.v1`
- **Partition key:** `aggregateId` for the Delivery
- **Important payload fields:** `deliveryId`, `orderId`, `assignmentId`, `status`, `failureReasonCategory`
- **Related Business Rules:** [BR-034](../.openspec/business-rules.md), [BR-036](../.openspec/business-rules.md)
- **Related status:** FAILED
- **Retry behavior:** transient consumer failure uses `dms.delivery-management.delivery-events.retry.v1`; exhausted or poison processing uses `dms.delivery-management.delivery-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.DeliveryFailed`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`delivery-failed.v1.json`](../examples/events/delivery-failed.v1.json)

### DeliveryCancelled

- **Version:** 1.0
- **Business meaning:** Eligible Delivery was cancelled with custody rules preserved.
- **Producer/owner:** Delivery Service
- **Consumers:** Order Service, Courier Service
- **Source aggregate:** Delivery
- **Trigger:** Eligible Delivery was cancelled with custody rules preserved.
- **Kafka topic:** `dms.delivery-management.delivery-events.v1`
- **Partition key:** `aggregateId` for the Delivery
- **Important payload fields:** `deliveryId`, `orderId`, `assignmentId`, `status`
- **Related Business Rules:** [BR-004](../.openspec/business-rules.md), [BR-005](../.openspec/business-rules.md), [BR-032](../.openspec/business-rules.md)
- **Related status:** CANCELLED
- **Retry behavior:** transient consumer failure uses `dms.delivery-management.delivery-events.retry.v1`; exhausted or poison processing uses `dms.delivery-management.delivery-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.DeliveryCancelled`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`delivery-cancelled.v1.json`](../examples/events/delivery-cancelled.v1.json)

## Courier Management

### CourierAvailabilityChanged

- **Version:** 1.0
- **Business meaning:** Courier availability changed through an allowed Courier status transition.
- **Producer/owner:** Courier Service
- **Consumers:** Assignment Service
- **Source aggregate:** Courier
- **Trigger:** Courier availability changed through an allowed Courier status transition.
- **Kafka topic:** `dms.courier-management.courier-events.v1`
- **Partition key:** `aggregateId` for the Courier
- **Important payload fields:** `courierId`, `status`
- **Related Business Rules:** [BR-008](../.openspec/business-rules.md), [BR-011](../.openspec/business-rules.md)
- **Related status:** AVAILABLE shown; any allowed Courier status may be carried
- **Retry behavior:** transient consumer failure uses `dms.courier-management.courier-events.retry.v1`; exhausted or poison processing uses `dms.courier-management.courier-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.CourierAvailabilityChanged`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`courier-availability-changed.v1.json`](../examples/events/courier-availability-changed.v1.json)

### CourierReserved

- **Version:** 1.0
- **Business meaning:** Courier was reserved for one Delivery before an Assignment offer.
- **Producer/owner:** Courier Service
- **Consumers:** Assignment Service
- **Source aggregate:** Courier
- **Trigger:** Courier was reserved for one Delivery before an Assignment offer.
- **Kafka topic:** `dms.courier-management.courier-events.v1`
- **Partition key:** `aggregateId` for the Courier
- **Important payload fields:** `courierId`, `deliveryId`, `status`, `reservationRequestId`
- **Related Business Rules:** [BR-010](../.openspec/business-rules.md), [BR-025](../.openspec/business-rules.md)
- **Related status:** RESERVED
- **Retry behavior:** transient consumer failure uses `dms.courier-management.courier-events.retry.v1`; exhausted or poison processing uses `dms.courier-management.courier-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.CourierReserved`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`courier-reserved.v1.json`](../examples/events/courier-reserved.v1.json)

### CourierReservationRejected

- **Version:** 1.0
- **Business meaning:** Courier reservation request was rejected without creating an active Assignment.
- **Producer/owner:** Courier Service
- **Consumers:** Assignment Service
- **Source aggregate:** Courier
- **Trigger:** Courier reservation request was rejected without creating an active Assignment.
- **Kafka topic:** `dms.courier-management.courier-events.v1`
- **Partition key:** `aggregateId` for the Courier
- **Important payload fields:** `courierId`, `deliveryId`, `reservationRequestId`, `failureReasonCategory`
- **Related Business Rules:** [BR-011](../.openspec/business-rules.md), [BR-025](../.openspec/business-rules.md), [BR-034](../.openspec/business-rules.md)
- **Related status:** Courier status unchanged
- **Retry behavior:** transient consumer failure uses `dms.courier-management.courier-events.retry.v1`; exhausted or poison processing uses `dms.courier-management.courier-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.CourierReservationRejected`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`courier-reservation-rejected.v1.json`](../examples/events/courier-reservation-rejected.v1.json)

## Assignment Management

### CourierReservationRequested

- **Version:** 1.0
- **Business meaning:** Assignment Service requested reservation of one eligible Courier for a Delivery.
- **Producer/owner:** Assignment Service
- **Consumers:** Courier Service
- **Source aggregate:** Assignment
- **Trigger:** Assignment Service requested reservation of one eligible Courier for a Delivery.
- **Kafka topic:** `dms.assignment-management.assignment-events.v1`
- **Partition key:** `aggregateId` for the Assignment
- **Important payload fields:** `deliveryId`, `courierId`, `reservationRequestId`
- **Related Business Rules:** [BR-010](../.openspec/business-rules.md), [BR-011](../.openspec/business-rules.md), [BR-025](../.openspec/business-rules.md)
- **Related status:** pre-Assignment reservation request
- **Retry behavior:** transient consumer failure uses `dms.assignment-management.assignment-events.retry.v1`; exhausted or poison processing uses `dms.assignment-management.assignment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.CourierReservationRequested`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`courier-reservation-requested.v1.json`](../examples/events/courier-reservation-requested.v1.json)

### CourierAssigned

- **Version:** 1.0
- **Business meaning:** OFFERED Assignment was created after confirmed Courier reservation.
- **Producer/owner:** Assignment Service
- **Consumers:** Delivery Service, Notification Adapter Service
- **Source aggregate:** Assignment
- **Trigger:** OFFERED Assignment was created after confirmed Courier reservation.
- **Kafka topic:** `dms.assignment-management.assignment-events.v1`
- **Partition key:** `aggregateId` for the Assignment
- **Important payload fields:** `assignmentId`, `deliveryId`, `courierId`, `status`, `expiresAt`, `attemptNumber`
- **Related Business Rules:** [BR-010](../.openspec/business-rules.md), [BR-013](../.openspec/business-rules.md), [BR-024](../.openspec/business-rules.md), [BR-025](../.openspec/business-rules.md)
- **Related status:** OFFERED
- **Retry behavior:** transient consumer failure uses `dms.assignment-management.assignment-events.retry.v1`; exhausted or poison processing uses `dms.assignment-management.assignment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.CourierAssigned`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`courier-assigned.v1.json`](../examples/events/courier-assigned.v1.json)

### AssignmentAccepted

- **Version:** 1.0
- **Business meaning:** Offered Courier accepted the Assignment before server-determined expiry.
- **Producer/owner:** Assignment Service
- **Consumers:** Delivery Service, Courier Service
- **Source aggregate:** Assignment
- **Trigger:** Offered Courier accepted the Assignment before server-determined expiry.
- **Kafka topic:** `dms.assignment-management.assignment-events.v1`
- **Partition key:** `aggregateId` for the Assignment
- **Important payload fields:** `assignmentId`, `deliveryId`, `courierId`, `status`, `respondedAt`
- **Related Business Rules:** [BR-012](../.openspec/business-rules.md), [BR-024](../.openspec/business-rules.md)
- **Related status:** ACCEPTED
- **Retry behavior:** transient consumer failure uses `dms.assignment-management.assignment-events.retry.v1`; exhausted or poison processing uses `dms.assignment-management.assignment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.AssignmentAccepted`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`assignment-accepted.v1.json`](../examples/events/assignment-accepted.v1.json)

### AssignmentDeclined

- **Version:** 1.0
- **Business meaning:** Offered Courier declined the Assignment with an allow-listed reason.
- **Producer/owner:** Assignment Service
- **Consumers:** Delivery Service, Courier Service
- **Source aggregate:** Assignment
- **Trigger:** Offered Courier declined the Assignment with an allow-listed reason.
- **Kafka topic:** `dms.assignment-management.assignment-events.v1`
- **Partition key:** `aggregateId` for the Assignment
- **Important payload fields:** `assignmentId`, `deliveryId`, `courierId`, `status`, `failureReasonCategory`
- **Related Business Rules:** [BR-013](../.openspec/business-rules.md), [BR-034](../.openspec/business-rules.md)
- **Related status:** DECLINED
- **Retry behavior:** transient consumer failure uses `dms.assignment-management.assignment-events.retry.v1`; exhausted or poison processing uses `dms.assignment-management.assignment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.AssignmentDeclined`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`assignment-declined.v1.json`](../examples/events/assignment-declined.v1.json)

### AssignmentExpired

- **Version:** 1.0
- **Business meaning:** Assignment offer expired without timely acceptance.
- **Producer/owner:** Assignment Service
- **Consumers:** Delivery Service, Courier Service
- **Source aggregate:** Assignment
- **Trigger:** Assignment offer expired without timely acceptance.
- **Kafka topic:** `dms.assignment-management.assignment-events.v1`
- **Partition key:** `aggregateId` for the Assignment
- **Important payload fields:** `assignmentId`, `deliveryId`, `courierId`, `status`, `expiresAt`
- **Related Business Rules:** [BR-013](../.openspec/business-rules.md), [BR-024](../.openspec/business-rules.md)
- **Related status:** EXPIRED
- **Retry behavior:** transient consumer failure uses `dms.assignment-management.assignment-events.retry.v1`; exhausted or poison processing uses `dms.assignment-management.assignment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.AssignmentExpired`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`assignment-expired.v1.json`](../examples/events/assignment-expired.v1.json)

### AssignmentFailed

- **Version:** 1.0
- **Business meaning:** Accepted Assignment or assignment attempt could not continue.
- **Producer/owner:** Assignment Service
- **Consumers:** Delivery Service, Courier Service
- **Source aggregate:** Assignment
- **Trigger:** Accepted Assignment or assignment attempt could not continue.
- **Kafka topic:** `dms.assignment-management.assignment-events.v1`
- **Partition key:** `aggregateId` for the Assignment
- **Important payload fields:** `assignmentId`, `deliveryId`, `courierId`, `status`, `failureReasonCategory`
- **Related Business Rules:** [BR-013](../.openspec/business-rules.md), [BR-034](../.openspec/business-rules.md), [BR-036](../.openspec/business-rules.md)
- **Related status:** FAILED
- **Retry behavior:** transient consumer failure uses `dms.assignment-management.assignment-events.retry.v1`; exhausted or poison processing uses `dms.assignment-management.assignment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.AssignmentFailed`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`assignment-failed.v1.json`](../examples/events/assignment-failed.v1.json)

### AssignmentCancelled

- **Version:** 1.0
- **Business meaning:** Eligible Assignment was cancelled by the owning workflow.
- **Producer/owner:** Assignment Service
- **Consumers:** Delivery Service, Courier Service
- **Source aggregate:** Assignment
- **Trigger:** Eligible Assignment was cancelled by the owning workflow.
- **Kafka topic:** `dms.assignment-management.assignment-events.v1`
- **Partition key:** `aggregateId` for the Assignment
- **Important payload fields:** `assignmentId`, `deliveryId`, `courierId`, `status`
- **Related Business Rules:** [BR-005](../.openspec/business-rules.md), [BR-013](../.openspec/business-rules.md), [BR-032](../.openspec/business-rules.md)
- **Related status:** CANCELLED
- **Retry behavior:** transient consumer failure uses `dms.assignment-management.assignment-events.retry.v1`; exhausted or poison processing uses `dms.assignment-management.assignment-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.AssignmentCancelled`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`assignment-cancelled.v1.json`](../examples/events/assignment-cancelled.v1.json)

## Notification Integration

### NotificationDeliveryFailed

- **Version:** 1.0
- **Business meaning:** Notification Service did not deliver a requested notification after applicable processing.
- **Producer/owner:** Notification Adapter Service
- **Consumers:** No required Kafka consumer in the current service catalog; the fact remains operationally observable.
- **Source aggregate:** NotificationAttempt
- **Trigger:** Notification Service did not deliver a requested notification after applicable processing.
- **Kafka topic:** `dms.notification-integration.notification-events.v1`
- **Partition key:** `aggregateId` for the NotificationAttempt
- **Important payload fields:** `notificationAttemptId`, `sourceEventId`, `failureCode`, `retryable`
- **Related Business Rules:** [BR-033](../.openspec/business-rules.md), [BR-034](../.openspec/business-rules.md)
- **Related status:** operational failure; not a business status
- **Retry behavior:** transient consumer failure uses `dms.notification-integration.notification-events.retry.v1`; exhausted or poison processing uses `dms.notification-integration.notification-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.NotificationDeliveryFailed`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`notification-delivery-failed.v1.json`](../examples/events/notification-delivery-failed.v1.json)

## Map Integration

### MapLookupFailed

- **Version:** 1.0
- **Business meaning:** Operationally material Map Provider lookup failed without fabricating map data.
- **Producer/owner:** Map Adapter Service
- **Consumers:** No required Kafka consumer in the current service catalog; the fact remains operationally observable.
- **Source aggregate:** MapLookup
- **Trigger:** Operationally material Map Provider lookup failed without fabricating map data.
- **Kafka topic:** `dms.map-integration.map-events.v1`
- **Partition key:** `aggregateId` for the MapLookup
- **Important payload fields:** `mapLookupId`, `lookupType`, `failureCode`, `retryable`
- **Related Business Rules:** [BR-034](../.openspec/business-rules.md)
- **Related status:** operational failure; not a business status
- **Retry behavior:** transient consumer failure uses `dms.map-integration.map-events.retry.v1`; exhausted or poison processing uses `dms.map-integration.map-events.dead-letter.v1`. Permanent business rejection is recorded rather than retried.
- **Idempotency:** deduplicate by `eventId`, then enforce aggregate version and current-state invariants before one business effect.
- **AsyncAPI:** [`components.messages.MapLookupFailed`](../api/asyncapi/asyncapi.yaml)
- **Example:** [`map-lookup-failed.v1.json`](../examples/events/map-lookup-failed.v1.json)

## Intentionally Excluded Event Names

- `WarehousePreparationCompleted` is not used because OpenSpec canonically names that owned fact `OrderPrepared`.
- Retry and dead-letter records are operational transport records, not new domain events; their topic policy is documented above.
- Duplicate processing does not create an event because BR-009 and BR-031 require it to create no duplicate business effect.
- Successful payment reconciliation produces the existing definitive `PaymentAuthorized`, `PaymentAuthorizationFailed`, or `PaymentAuthorizationVoided` fact; no second event name is needed.
- Technical exceptions without business meaning remain telemetry or dead-letter diagnostics and are not domain events.

## Related Documents

[OpenSpec entry point](../.openspec/README.md), [microservices](../.openspec/microservices.md), [business processes](../.openspec/business-processes.md), [business rules](../.openspec/business-rules.md), [status models](../.openspec/status-models.md), [messaging guidelines](../.openspec/messaging-guidelines.md), [architecture decisions](../.openspec/decisions.md), [OpenAPI contract](../api/openapi/openapi.yaml).

