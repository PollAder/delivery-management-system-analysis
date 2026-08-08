# Order Cancellation

## Purpose

Trace an eligible Customer cancellation and distributed compensation convergence.

## Preconditions, actors, and initial state

Owning Customer is authenticated; Order is before Delivery `PICKED_UP`; current Order ETag is known. Actors are Customer and Order, Payment, Warehouse, Assignment, Delivery services.

## Flow

| Step | HTTP operations | Kafka events | State transitions | Persistence effects |
|---:|---|---|---|---|
| 1 | `getOrder`, `requestOrderCancellation` | `OrderCancellationRequested` | Eligibility/version serialized; cancellation accepted asynchronously | cancellation operation, idempotency, History and outbox |
| 2 | None—event choreography | `PaymentAuthorizationVoidPending`, `PaymentAuthorizationVoided`, `WarehousePreparationCancelled`, `AssignmentCancelled`, `DeliveryCancelled` as applicable | Active eligible work converges to cancellation states; authorized Payment reaches `VOIDED` before finality | Each owner updates local aggregate, History, inbox/outbox |
| 3 | `getOrder` | `OrderCancelled` | Order reaches terminal `CANCELLED` | terminal Order/History/outbox |

## Expected outcome

No new work starts, and accepted cancellation converges without refund semantics or cross-service transaction claims.

## Failure or alternative branches

If pickup commits first, ordinary Customer cancellation returns a business rejection. If preparation is already `READY`, warehouse disposition is recorded without rewriting preparation to `CANCELLED`. Failed void leaves convergence incomplete unless an authorized exception is recorded.

## Traceability

| Type | References |
|---|---|
| Rules/statuses | BR-004, BR-005, BR-009, BR-023, BR-029, BR-032, BR-037; applicable canonical `CANCELLED`, `VOID_PENDING`, `VOIDED` transitions |
| Contracts | `getOrder`, `requestOrderCancellation`; events listed above |
| Diagrams | [Cancellation sequence](../../diagrams/sequence/order-cancellation.puml), [BPMN index](../../diagrams/bpmn/README.md), [Order component](../../diagrams/c4/component-order-service.puml) |
| Persistence | cancellation operation; owned Order, Payment, preparation, Delivery, Assignment records; History/outbox/inbox |

