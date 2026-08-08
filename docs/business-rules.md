# Business Rules

## Purpose

Provide a reviewer-friendly catalog of the canonical Business Rules. Rule identifiers and semantics are governed by [OpenSpec](../.openspec/business-rules.md); this page organizes them for navigation and traceability.

## Rule catalog

| ID | Domain | Rule | Trigger / condition and required outcome | Related statuses |
|---|---|---|---|---|
| BR-001 | Payment | — Payment prerequisite | Warehouse preparation must not start until the Payment is `AUTHORIZED`. | AUTHORIZED |
| BR-002 | Payment | — Single authorization | An Order has at most one successful Payment authorization. Duplicate or ambiguous attempts use the same provider idempotency identity and reconciliation. | Applicable owned state |
| BR-003 | Payment | — Payment failure | A definitive authorization rejection sets Payment to `FAILED` and Order to `PAYMENT_FAILED`; fulfillment must not proceed. | FAILED, PAYMENT_FAILED |
| BR-004 | Cancellation | — Cancellation eligibility | Customer cancellation is allowed before Delivery reaches `PICKED_UP`. Later cancellation requires an authorized Support Operator and an explicitly supported recovery; after `DELIVERED`, `CONFIRMED`, or `COMPLETED` it is forbidden. | PICKED_UP, DELIVERED, CONFIRMED, COMPLETED |
| BR-005 | Cancellation | — Cancellation convergence | Accepted cancellation stops new work and causes eligible active Payment, preparation, Assignment, and Delivery work to converge to terminal cancellation states. | Applicable owned state |
| BR-006 | Delivery | — Confirmation authority | Only the owning Customer or an authorized Support Operator with recorded evidence and reason may confirm a Delivery. | Applicable owned state |
| BR-007 | Delivery | — Confirmation prerequisite | Delivery may be confirmed only from `DELIVERED`; confirmation is idempotent and records actor and time. | DELIVERED |
| BR-008 | Governance / recovery | — Transition enforcement | Every state change must be listed as allowed in [status-models.md](status-models.md); all other transitions are forbidden. | Applicable owned state |
| BR-009 | Command safety | — Duplicate commands | Equivalent commands with the same idempotency key and actor scope return the original outcome and create no additional business effect. Reuse with different content is rejected. | Applicable owned state |
| BR-010 | Assignment / Courier | — One active assignment | A Delivery may have at most one Assignment in `OFFERED` or `ACCEPTED`. | OFFERED, ACCEPTED |
| BR-011 | Assignment / Courier | — Courier eligibility | A Courier must be `AVAILABLE`, authorized for delivery work, and not committed elsewhere when offered an Assignment. | AVAILABLE |
| BR-012 | Assignment / Courier | — Assignment acceptance | Only the offered Courier may accept before expiry; acceptance commits both Assignment and Courier availability atomically within the owning boundaries through convergent events. | Applicable owned state |
| BR-013 | Assignment / Courier | — Reassignment | Declined, expired, or failed Assignment must be terminal before another active Assignment is created. | Applicable owned state |
| BR-014 | Preparation | — Preparation integrity | A Warehouse Employee may mark preparation `READY` only after all OrderItems and packaging checks are complete. | READY |
| BR-015 | Preparation | — Preparation failure | A failed preparation records a reason, prevents Delivery creation, and requires an authorized retry or cancellation decision. | Applicable owned state |
| BR-016 | Preparation | — Delivery creation | Exactly one Delivery is created for an Order after preparation becomes `READY`. | READY |
| BR-017 | Delivery | — Completion | Delivery reaches `COMPLETED` only after `CONFIRMED`; Order reaches `COMPLETED` only after Delivery completion. | COMPLETED, CONFIRMED |
| BR-018 | Governance / recovery | — History | Every status transition and privileged corrective action creates immutable History with actor/system identity, time, prior/new state where applicable, reason, Request ID, and Correlation ID. | Applicable owned state |
| BR-019 | Order | — Order validity | Order creation requires an authenticated Customer, an Address that is structurally valid and serviceable, at least one OrderItem, positive integer quantity for every OrderItem, an immutable fulfillment amount/currency snapshot, and a unique creation idempotency key. | Applicable owned state |
| BR-020 | Order | — Immutable fulfillment snapshot | OrderItems, the Order Address snapshot, fulfillment amount, and currency cannot change after Order creation. A material correction requires cancellation and a new Order. | Applicable owned state |
| BR-021 | Order | — Address independence | Updating or retiring a Customer Address must not change the Address snapshot of an existing Order or Delivery. | Applicable owned state |
| BR-022 | Payment | — Authorization ambiguity | A timeout or unknown Payment Provider response keeps Payment `PENDING`; Payment Service must reconcile using the provider reference/idempotency identity before issuing another authorization. | PENDING |
| BR-023 | Payment | — Void before cancellation finality | If an accepted cancellation concerns an `AUTHORIZED` Payment, Order must not become `CANCELLED` until Payment is `VOIDED` or an authorized exception explicitly records unresolved compensation and exposes it operationally. | AUTHORIZED, CANCELLED, VOIDED |
| BR-024 | Assignment / Courier | — Assignment expiry | Assignment Service determines expiry from server time. A late acceptance is rejected, and exactly one of acceptance or expiry wins through optimistic concurrency. | Applicable owned state |
| BR-025 | Assignment / Courier | — Courier reservation | An Assignment may become `OFFERED` only after Courier Service confirms reservation for that Delivery; a failed reservation cannot create an active Assignment. | OFFERED |
| BR-026 | Delivery | — Pickup authority and prerequisite | Only the Courier of the `ACCEPTED` Assignment may record pickup, and only when Delivery is `ACCEPTED` and preparation is `READY`. | ACCEPTED, READY |
| BR-027 | Delivery | — Handoff evidence | Only the committed Courier may mark Delivery `DELIVERED`; the action records server time and configured evidence. It does not itself confirm receipt. | DELIVERED |
| BR-028 | Delivery | — Delayed confirmation | An unconfirmed `DELIVERED` Delivery remains `DELIVERED`; it must trigger reminders and Support review after configurable thresholds and must never auto-confirm without an approved policy and new ADR/business rule. | DELIVERED |
| BR-029 | Command safety | — Concurrent command control | Commands use the aggregate version current when the decision was made. A stale competing command is rejected without side effects, even if its requested transition would otherwise be valid. | Applicable owned state |
| BR-030 | Integration | — Event ownership | A service may publish a domain event only after durably recording the fact it owns; consumers must not infer that an accepted command is a completed fact. | Applicable owned state |
| BR-031 | Integration | — Event duplication and order | Duplicate events create no duplicate effect. A stale event cannot move an aggregate backward; a detected sequence gap or ownership conflict is recorded and reconciled. | Applicable owned state |
| BR-032 | Cancellation | — Cancellation race | Pickup and cancellation are serialized by authoritative aggregate versions. If pickup commits first, ordinary Customer cancellation is rejected; if cancellation eligibility commits first, later pickup is rejected. | Applicable owned state |
| BR-033 | Integration | — Notification independence | Notification failure never reverses an otherwise valid Payment, preparation, Assignment, Delivery, or Order transition; failure remains visible and retryable under integration policy. | Applicable owned state |
| BR-034 | Governance / recovery | — Failure reasons | Every business failure, decline, cancellation, suspension, and privileged recovery records an allow-listed reason category and optional sanitized explanation; secrets and unnecessary PII are forbidden. | Applicable owned state |
| BR-035 | Integration | — Referential existence | A service must verify or derive from a trusted owned event that referenced business identifiers exist before creating dependent state; unknown references are rejected or dead-lettered without partial creation. | Applicable owned state |
| BR-036 | Governance / recovery | — Retry authorization | Retry from `PAYMENT_FAILED`, `PREPARATION_FAILED`, `ASSIGNMENT_FAILED`, or Delivery `FAILED` requires current eligibility, an authorized actor/system policy, a new attempt identity, and preserved prior History. | PAYMENT_FAILED, PREPARATION_FAILED, ASSIGNMENT_FAILED, FAILED |
| BR-037 | Cancellation | — Prepared-package cancellation | Cancelling an Order after preparation is `READY` requires an explicit warehouse disposition outcome; preparation remains `READY`, while Delivery/Assignment work is cancelled if eligible. | READY |
| BR-038 | Delivery | — Completion uniqueness | Confirmation and completion may occur once only. Retries return the recorded outcome, and later conflicting evidence is handled as a Support case without reopening terminal states. | Applicable owned state |

## Using the catalog

Rules are enforced only by the owning service and must be evaluated with the [canonical status models](status-models.md). REST commands expose applicable validation, idempotency, and concurrency outcomes in [OpenAPI](../api/openapi/openapi.yaml); cross-service facts are defined by [AsyncAPI](../api/asyncapi/asyncapi.yaml). The [scenario set](../examples/scenarios/) demonstrates representative successful, failure, duplicate, cancellation, and reconciliation paths.
