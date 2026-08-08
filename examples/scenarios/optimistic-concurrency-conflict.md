# Optimistic Concurrency Conflict

## Purpose

Show a stale competing command rejected without a business side effect.

## Preconditions, actors, and initial state

Two authorized requests read the same nonterminal Order ETag/version. Actors are Customer or authorized Support Operator and Order Service.

## Flow

| Step | HTTP operations | Kafka events | State transitions | Persistence effects |
|---:|---|---|---|---|
| 1 | Two `getOrder` calls | None | Both decisions observe version 3 | Read-only |
| 2 | First `requestOrderCancellation` with `If-Match: "3"` | `OrderCancellationRequested` | Eligible cancellation decision commits and increments version | cancellation, History, idempotency and outbox commit |
| 3 | Second command with stale `If-Match: "3"` | None | No transition; `412 Precondition Failed` | no History/outbox/business side effect |
| 4 | `getOrder` refresh | None | Caller sees authoritative current version/state | Read-only |

## Expected outcome

Only one competing mutation wins; the stale caller must refresh before making a new decision.

## Failure or alternative branches

Missing `If-Match` returns `428`. A current version can still receive `422` if the requested transition violates a Business Rule.

## Traceability

| Type | References |
|---|---|
| Rules/statuses | BR-004, BR-009, BR-029, BR-032; current Order transition only |
| Contracts | `getOrder`, `requestOrderCancellation`; `OrderCancellationRequested` |
| Diagrams | [Concurrency sequence](../../diagrams/sequence/optimistic-concurrency-conflict.puml), [BPMN index](../../diagrams/bpmn/README.md), [Order component](../../diagrams/c4/component-order-service.puml) |
| Persistence | `order_service.orders.version`, cancellation/idempotency records, `order_history`, `outbox_events` |

