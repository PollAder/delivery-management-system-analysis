# Status Models

## Purpose

Summarize the six canonical lifecycle models. All unlisted transitions are forbidden; the complete guard semantics are authoritative in [OpenSpec](../.openspec/status-models.md).

## Canonical Models

| Aggregate / state owner | Canonical statuses | Principal successful flow | Terminal states | Important rules |
|---|---|---|---|---|
| Order | `CREATED`, `PAYMENT_PENDING`, `AUTHORIZED`, `PREPARING`, `READY_FOR_DELIVERY`, `OUT_FOR_DELIVERY`, `DELIVERED`, `COMPLETED`, `PAYMENT_FAILED`, `PREPARATION_FAILED`, `DELIVERY_FAILED`, `CANCELLED` | `CREATED -> PAYMENT_PENDING -> AUTHORIZED -> PREPARING -> READY_FOR_DELIVERY -> OUT_FOR_DELIVERY -> DELIVERED -> COMPLETED` | `COMPLETED`, `CANCELLED` | BR-003–BR-005, BR-017, BR-023, BR-032 |
| Payment | `PENDING`, `AUTHORIZED`, `VOID_PENDING`, `FAILED`, `VOIDED`, `CANCELLED` | `PENDING -> AUTHORIZED`; cancellation: `AUTHORIZED -> VOID_PENDING -> VOIDED` | `FAILED`, `VOIDED`, `CANCELLED` | BR-001–BR-003, BR-022–BR-023 |
| Preparation | `NOT_STARTED`, `PREPARING`, `READY`, `FAILED`, `CANCELLED` | `NOT_STARTED -> PREPARING -> READY` | `READY`, `CANCELLED`; `FAILED` may retry | BR-001, BR-014–BR-016, BR-036–BR-037 |
| Delivery | `CREATED`, `ASSIGNING`, `ASSIGNED`, `ACCEPTED`, `PICKED_UP`, `DELIVERED`, `CONFIRMED`, `COMPLETED`, `ASSIGNMENT_FAILED`, `FAILED`, `CANCELLED` | `CREATED -> ASSIGNING -> ASSIGNED -> ACCEPTED -> PICKED_UP -> DELIVERED -> CONFIRMED -> COMPLETED` | `COMPLETED`, `CANCELLED`; failure branches require controlled recovery | BR-004, BR-006–BR-007, BR-016–BR-017, BR-026–BR-028 |
| Courier | `OFFLINE`, `AVAILABLE`, `RESERVED`, `BUSY`, `SUSPENDED` | `OFFLINE -> AVAILABLE -> RESERVED -> BUSY -> AVAILABLE/OFFLINE` | None; `SUSPENDED` exits only to `OFFLINE` | BR-011–BR-012, BR-025 |
| Assignment | `OFFERED`, `ACCEPTED`, `DECLINED`, `EXPIRED`, `COMPLETED`, `FAILED`, `CANCELLED` | `OFFERED -> ACCEPTED -> COMPLETED` | `DECLINED`, `EXPIRED`, `COMPLETED`, `FAILED`, `CANCELLED` | BR-010–BR-013, BR-024 |

## Cross-model Synchronization

Payment authorization/failure advances Order from `PAYMENT_PENDING`; preparation start/readiness advances Order through `PREPARING` and `READY_FOR_DELIVERY`; Delivery pickup, handoff, and completion advance Order through `OUT_FOR_DELIVERY`, `DELIVERED`, and `COMPLETED`. `OFFERED` Assignment corresponds to Delivery `ASSIGNED`; accepted Assignment leads to Delivery `ACCEPTED` and Courier `BUSY` after reservation.

Synchronization is event-driven and may lag. A consumer applies a transition only when its owned current state admits it. Duplicate, stale, sequence-gap, or conflicting events are recorded and reconciled rather than forcing a transition.

## Critical Guards

- Delivery cannot be confirmed before `DELIVERED` and never auto-confirms.
- Ordinary Customer cancellation is forbidden after Delivery reaches `PICKED_UP`.
- Late Assignment acceptance cannot reopen `EXPIRED`.
- A stale command fails without side effects.
- A terminal state has no ordinary outgoing transition.

## Validation

Canonical enum sets match [OpenAPI](../api/openapi/openapi.yaml), [AsyncAPI](../api/asyncapi/asyncapi.yaml), SQL constraints, BPMN, sequence diagrams, and examples with zero mismatches in the [final QA report](../FINAL_QA_REPORT.md).
