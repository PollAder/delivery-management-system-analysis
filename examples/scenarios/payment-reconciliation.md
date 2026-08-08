# Payment Reconciliation

## Purpose

Resolve an ambiguous provider response without issuing a duplicate authorization.

## Preconditions, actors, and initial state

Payment Provider response was timeout/unknown; Payment remains `PENDING` with provider reference and idempotency identity. Actors are Support Operator, Payment Service, Payment Provider, and Order Service.

## Flow

| Step | HTTP operations | Kafka events | State transitions | Persistence effects |
|---:|---|---|---|---|
| 1 | `getPayment` | `PaymentAuthorizationPending` already occurred | Payment remains `PENDING` | ambiguity and provider identity retained |
| 2 | `reconcilePayment` with current ETag and new attempt key | None until a definitive owned fact | No premature state change; provider is queried by known identity | reconciliation attempt/idempotency/History evidence |
| 3 | `getPayment` | One of `PaymentAuthorized` or `PaymentAuthorizationFailed` when definitive | Payment `PENDING -> AUTHORIZED` or `PENDING -> FAILED`; corresponding Order convergence | Payment update, History/outbox; Order inbox/update |

## Expected outcome

One definitive authorization outcome and no second authorization request caused by uncertainty.

## Failure or alternative branches

Continued ambiguity leaves Payment `PENDING`. Stale `If-Match` yields `412`; unauthorized or ineligible retry is rejected. Cancellation of an authorized Payment follows voiding, not refund.

## Traceability

| Type | References |
|---|---|
| Rules/statuses | BR-002, BR-009, BR-022, BR-029, BR-030, BR-036; Payment `PENDING -> AUTHORIZED` or `FAILED` |
| Contracts | `getPayment`, `reconcilePayment`; `PaymentAuthorizationPending`, `PaymentAuthorized`, `PaymentAuthorizationFailed` |
| Diagrams | [Reconciliation sequence](../../diagrams/sequence/payment-reconciliation.puml), [BPMN index](../../diagrams/bpmn/README.md), [Payment component](../../diagrams/c4/component-payment-service.puml) |
| Persistence | `payment_service.payments`, `payment_history`, `idempotency_records`, `outbox_events`; Order Service inbox/Order/History |
