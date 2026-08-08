# Payment Failure

## Purpose

Show a definitive authorization rejection preventing fulfillment.

## Preconditions, actors, and initial state

Customer has submitted a valid Order. Order is `PAYMENT_PENDING`; Payment is `PENDING`. Actors are Customer, Payment Service, Payment Provider, Order Service, and Notification Adapter Service.

## Flow

| Step | HTTP operations | Kafka events | State transitions | Persistence effects |
|---:|---|---|---|---|
| 1 | `createOrder`, optionally `getOrder`/`getPayment` | `OrderCreated`, `PaymentAuthorizationPending` | Order `CREATED -> PAYMENT_PENDING`; Payment created `PENDING` | Order/Payment, History, outboxes/inboxes |
| 2 | None—provider interaction is internal | `PaymentAuthorizationFailed` | Payment `PENDING -> FAILED`; Order `PAYMENT_PENDING -> PAYMENT_FAILED` | failure category, History and outbox appended |

## Expected outcome

No preparation or Delivery is created. The definitive failure remains visible; a later retry requires authorized policy, new attempt identity, and preserved History.

## Failure or alternative branches

A timeout is not a definitive failure: Payment stays `PENDING` and follows payment reconciliation. Notification failure is independent.

## Traceability

| Type | References |
|---|---|
| Rules/statuses | BR-001–BR-003, BR-022, BR-030, BR-034, BR-036; Order `PAYMENT_PENDING -> PAYMENT_FAILED`; Payment `PENDING -> FAILED` |
| Contracts | `createOrder`, `getOrder`, `getPayment`; `OrderCreated`, `PaymentAuthorizationPending`, `PaymentAuthorizationFailed` |
| Diagrams | [Payment authorization sequence](../../diagrams/sequence/order-creation-and-payment-authorization.puml), [BPMN index](../../diagrams/bpmn/README.md), [Payment component](../../diagrams/c4/component-payment-service.puml) |
| Persistence | `order_service.orders`, `payment_service.payments`, local History/outbox/inbox |

