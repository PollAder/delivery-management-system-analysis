# Business Processes

## Purpose
Specify inputs, steps, outputs, outcomes, and failure scenarios for business workflows.

## Scope
Happy path, cancellation, assignment recovery, and operational exception handling.

## Assumptions
- Status transitions are authoritative only in [status-models.md](status-models.md).
- Rules referenced below are authoritative in [business-rules.md](business-rules.md).

## BP-001 Fulfill an Order
**Input:** authenticated Customer, valid Address, one or more OrderItems, idempotency key.

**Steps:**
1. Order Service validates and creates the Order.
2. Payment Service requests authorization from the Payment Provider.
3. On authorization, Warehouse Service starts and completes preparation.
4. Delivery Service creates the Delivery.
5. Assignment Service selects a Courier and creates an Assignment.
6. Courier accepts the Assignment and collects the prepared Order.
7. Courier delivers the Order and records handoff.
8. Customer confirms receipt.
9. Delivery Service completes the Delivery; Order Service records overall completion.

**Output:** completed Order and Delivery with immutable History and correlated events.

**Business outcome:** the Customer receives the authorized and prepared Order with end-to-end traceability.

**Failures:** validation rejects creation; duplicate creation returns the original result or rejects a mismatched payload; authorization may decline, time out, or remain ambiguous; provider reconciliation may disagree with the local result; preparation may fail or complete concurrently with cancellation; assignment may be declined, expire, lose reservation, or exhaust candidates; pickup may race cancellation; the Courier may fail before or after custody transfer; handoff evidence may be disputed; confirmation may be delayed; events may be duplicated, stale, or temporarily unavailable. Each failure enters an allowed state, is observable, and follows retry/manual recovery rules without skipping states.

## BP-002 Cancel an Order
**Input:** Customer or authorized Support Operator cancellation request, reason, idempotency key.

**Steps:** validate authority, aggregate version, and cancellation eligibility; atomically record cancellation intent; publish `OrderCancellationRequested`; stop unstarted downstream work; void authorization if present; cancel active preparation, Assignment, and Delivery only where their current states permit; obtain warehouse disposition if already prepared; observe required outcome events; converge the Order to `CANCELLED` only under BR-023 and BR-037.

**Output:** cancelled Order or a business rejection explaining why cancellation is forbidden.

**Business outcome:** prevent avoidable fulfillment after a valid request.

**Failures:** concurrent pickup can make cancellation ineligible; provider void can be transient or definitively unsuccessful; preparation may already be `READY`; an Assignment acceptance may be in flight; downstream convergence can lag; events can be duplicated or dead-lettered. Retried requests return the original outcome, incomplete compensation is exposed, and no timeout is presented as successful final cancellation.

## BP-003 Reassign a Courier
**Input:** Delivery needing assignment after decline, expiry, or loss of courier eligibility.

**Steps:** close the prior Assignment; release its Courier reservation; recalculate eligible candidates; request reservation of one candidate; after confirmed reservation create one new `OFFERED` Assignment; notify the candidate; serialize acceptance against expiry; repeat within configured attempt/time limits.

**Output:** accepted Assignment or AssignmentFailed.

**Business outcome:** obtain one committed Courier without simultaneous active commitments.

**Failures:** no candidate, stale availability projection, rejected reservation, Map Provider degradation, notification failure, repeated expiry, late acceptance, or conflicting acceptance; serialize per Delivery, release leaked reservations idempotently, and escalate exhaustion.

## BP-004 Handle an Exception
**Input:** alert, failed state, Customer/Courier report, and Correlation ID where available.

**Steps:** Support Operator inspects History and telemetry; verifies current owner/state; selects an explicitly allowed recovery; supplies reason; system authorizes, applies idempotently, and audits the action.

**Output:** recovered workflow or documented unresolved incident.

**Business outcome:** controlled recovery without silent data mutation.

**Failures:** insufficient permission, stale state, forbidden transition, or unavailable dependency results in no unsafe mutation.

## BP-005 Reconcile an Ambiguous Payment
**Input:** Payment in `PENDING` after timeout/unknown provider result, provider idempotency identity, Correlation ID.

**Steps:** prevent a second independent authorization; query or otherwise reconcile with Payment Provider; validate the returned Order reference, amount, and currency; record `AUTHORIZED` or `FAILED` only for a definitive result; retain `PENDING` and schedule bounded retry for continuing ambiguity; alert after the operational threshold.

**Output:** definitive Payment result or visible unresolved Payment.

**Business outcome:** avoid both duplicate authorization and false authorization failure.

**Failures:** provider remains unavailable, returns contradictory records, or cannot locate the identity. Contradiction requires Support review and does not start preparation.

## BP-006 Confirm a Delivery
**Input:** owning Customer or authorized Support Operator, Delivery in `DELIVERED`, evidence/reason required by actor type, idempotency key, aggregate version.

**Steps:** authorize actor/resource relationship; validate version and `DELIVERED` state; record confirmation actor/time/evidence; transition to `CONFIRMED`; complete Delivery exactly once; publish confirmation and completion facts; let Order Service converge.

**Output:** confirmed and completed Delivery or a stable business rejection.

**Business outcome:** close delivery using explicit receipt evidence.

**Failures:** duplicate confirmation returns the original result; mismatched idempotency payload, stale version, wrong Customer, premature confirmation, or disputed handoff creates no invalid transition. Delayed confirmation follows BR-028.

## Related Documents
[business-rules.md](business-rules.md), [status-models.md](status-models.md), [stakeholders.md](stakeholders.md).
