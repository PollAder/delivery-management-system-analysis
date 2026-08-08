# Business Rules

## Purpose
Provide the authoritative, uniquely identified business rules.

## Scope
Payment, cancellation, confirmation, transitions, duplicates, assignment, and warehouse preparation.

## Assumptions
- Rule violations are business errors and do not silently alter state.
- Status names and transitions come from [status-models.md](status-models.md).

## Rules
- **BR-001 — Payment prerequisite:** Warehouse preparation must not start until the Payment is `AUTHORIZED`.
- **BR-002 — Single authorization:** An Order has at most one successful Payment authorization. Duplicate or ambiguous attempts use the same provider idempotency identity and reconciliation.
- **BR-003 — Payment failure:** A definitive authorization rejection sets Payment to `FAILED` and Order to `PAYMENT_FAILED`; fulfillment must not proceed.
- **BR-004 — Cancellation eligibility:** Customer cancellation is allowed before Delivery reaches `PICKED_UP`. Later cancellation requires an authorized Support Operator and an explicitly supported recovery; after `DELIVERED`, `CONFIRMED`, or `COMPLETED` it is forbidden.
- **BR-005 — Cancellation convergence:** Accepted cancellation stops new work and causes eligible active Payment, preparation, Assignment, and Delivery work to converge to terminal cancellation states.
- **BR-006 — Confirmation authority:** Only the owning Customer or an authorized Support Operator with recorded evidence and reason may confirm a Delivery.
- **BR-007 — Confirmation prerequisite:** Delivery may be confirmed only from `DELIVERED`; confirmation is idempotent and records actor and time.
- **BR-008 — Transition enforcement:** Every state change must be listed as allowed in [status-models.md](status-models.md); all other transitions are forbidden.
- **BR-009 — Duplicate commands:** Equivalent commands with the same idempotency key and actor scope return the original outcome and create no additional business effect. Reuse with different content is rejected.
- **BR-010 — One active assignment:** A Delivery may have at most one Assignment in `OFFERED` or `ACCEPTED`.
- **BR-011 — Courier eligibility:** A Courier must be `AVAILABLE`, authorized for delivery work, and not committed elsewhere when offered an Assignment.
- **BR-012 — Assignment acceptance:** Only the offered Courier may accept before expiry; acceptance commits both Assignment and Courier availability atomically within the owning boundaries through convergent events.
- **BR-013 — Reassignment:** Declined, expired, or failed Assignment must be terminal before another active Assignment is created.
- **BR-014 — Preparation integrity:** A Warehouse Employee may mark preparation `READY` only after all OrderItems and packaging checks are complete.
- **BR-015 — Preparation failure:** A failed preparation records a reason, prevents Delivery creation, and requires an authorized retry or cancellation decision.
- **BR-016 — Delivery creation:** Exactly one Delivery is created for an Order after preparation becomes `READY`.
- **BR-017 — Completion:** Delivery reaches `COMPLETED` only after `CONFIRMED`; Order reaches `COMPLETED` only after Delivery completion.
- **BR-018 — History:** Every status transition and privileged corrective action creates immutable History with actor/system identity, time, prior/new state where applicable, reason, Request ID, and Correlation ID.
- **BR-019 — Order validity:** Order creation requires an authenticated Customer, an Address that is structurally valid and serviceable, at least one OrderItem, positive integer quantity for every OrderItem, an immutable fulfillment amount/currency snapshot, and a unique creation idempotency key.
- **BR-020 — Immutable fulfillment snapshot:** OrderItems, the Order Address snapshot, fulfillment amount, and currency cannot change after Order creation. A material correction requires cancellation and a new Order.
- **BR-021 — Address independence:** Updating or retiring a Customer Address must not change the Address snapshot of an existing Order or Delivery.
- **BR-022 — Authorization ambiguity:** A timeout or unknown Payment Provider response keeps Payment `PENDING`; Payment Service must reconcile using the provider reference/idempotency identity before issuing another authorization.
- **BR-023 — Void before cancellation finality:** If an accepted cancellation concerns an `AUTHORIZED` Payment, Order must not become `CANCELLED` until Payment is `VOIDED` or an authorized exception explicitly records unresolved compensation and exposes it operationally.
- **BR-024 — Assignment expiry:** Assignment Service determines expiry from server time. A late acceptance is rejected, and exactly one of acceptance or expiry wins through optimistic concurrency.
- **BR-025 — Courier reservation:** An Assignment may become `OFFERED` only after Courier Service confirms reservation for that Delivery; a failed reservation cannot create an active Assignment.
- **BR-026 — Pickup authority and prerequisite:** Only the Courier of the `ACCEPTED` Assignment may record pickup, and only when Delivery is `ACCEPTED` and preparation is `READY`.
- **BR-027 — Handoff evidence:** Only the committed Courier may mark Delivery `DELIVERED`; the action records server time and configured evidence. It does not itself confirm receipt.
- **BR-028 — Delayed confirmation:** An unconfirmed `DELIVERED` Delivery remains `DELIVERED`; it must trigger reminders and Support review after configurable thresholds and must never auto-confirm without an approved policy and new ADR/business rule.
- **BR-029 — Concurrent command control:** Commands use the aggregate version current when the decision was made. A stale competing command is rejected without side effects, even if its requested transition would otherwise be valid.
- **BR-030 — Event ownership:** A service may publish a domain event only after durably recording the fact it owns; consumers must not infer that an accepted command is a completed fact.
- **BR-031 — Event duplication and order:** Duplicate events create no duplicate effect. A stale event cannot move an aggregate backward; a detected sequence gap or ownership conflict is recorded and reconciled.
- **BR-032 — Cancellation race:** Pickup and cancellation are serialized by authoritative aggregate versions. If pickup commits first, ordinary Customer cancellation is rejected; if cancellation eligibility commits first, later pickup is rejected.
- **BR-033 — Notification independence:** Notification failure never reverses an otherwise valid Payment, preparation, Assignment, Delivery, or Order transition; failure remains visible and retryable under integration policy.
- **BR-034 — Failure reasons:** Every business failure, decline, cancellation, suspension, and privileged recovery records an allow-listed reason category and optional sanitized explanation; secrets and unnecessary PII are forbidden.
- **BR-035 — Referential existence:** A service must verify or derive from a trusted owned event that referenced business identifiers exist before creating dependent state; unknown references are rejected or dead-lettered without partial creation.
- **BR-036 — Retry authorization:** Retry from `PAYMENT_FAILED`, `PREPARATION_FAILED`, `ASSIGNMENT_FAILED`, or Delivery `FAILED` requires current eligibility, an authorized actor/system policy, a new attempt identity, and preserved prior History.
- **BR-037 — Prepared-package cancellation:** Cancelling an Order after preparation is `READY` requires an explicit warehouse disposition outcome; preparation remains `READY`, while Delivery/Assignment work is cancelled if eligible.
- **BR-038 — Completion uniqueness:** Confirmation and completion may occur once only. Retries return the recorded outcome, and later conflicting evidence is handled as a Support case without reopening terminal states.

## Related Documents
[status-models.md](status-models.md), [business-processes.md](business-processes.md), [error-handling.md](error-handling.md).
