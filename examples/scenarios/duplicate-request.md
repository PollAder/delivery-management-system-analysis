# Duplicate Request

## Purpose

Demonstrate safe command retry and rejection of unsafe Idempotency key reuse.

## Preconditions, actors, and initial state

Authenticated Customer; valid Order body; unused Idempotency key. Actors are Customer and Order Service; no Order exists for this command identity.

## Flow

| Step | HTTP operations | Kafka events | State transitions | Persistence effects |
|---:|---|---|---|---|
| 1 | `createOrder` | `OrderCreated` | One Order created as `CREATED` | Order aggregate, History, idempotency record and outbox in one local transaction |
| 2 | Exact `createOrder` retry with same actor/key/body | None additional | No additional transition | original recorded response is returned; no duplicate rows/effect |
| 3 | Optional same key with different body | None | Rejected with `409 Conflict` | mismatch may be audited; original outcome unchanged |

## Expected outcome

One Order and one `OrderCreated` fact, regardless of equivalent retries.

## Failure or alternative branches

A new command uses a new Idempotency key. A retry normally uses a new Request ID while preserving the Correlation ID.

## Traceability

| Type | References |
|---|---|
| Rules/statuses | BR-009, BR-018–BR-020, BR-030; Order `CREATED` |
| Contracts | `createOrder`; `OrderCreated` |
| Diagrams | [Order creation sequence](../../diagrams/sequence/order-creation-and-payment-authorization.puml), [BPMN index](../../diagrams/bpmn/README.md), [Order component](../../diagrams/c4/component-order-service.puml) |
| Persistence | `order_service.orders`, `order_items`, `idempotency_records`, `order_history`, `outbox_events` |

