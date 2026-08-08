# Status Models

## Purpose
Define all canonical statuses, allowed transitions, forbidden transitions, and textual state flows.

## Scope
Order, Payment, warehouse preparation, Delivery, Courier, and Assignment state models.

## Assumptions
- All unlisted transitions are forbidden.
- Terminal statuses have no outgoing transitions except an explicitly documented administrative correction, which is not currently defined.

## Order Status
| Status | Meaning | Allowed next statuses |
|---|---|---|
| `CREATED` | Order accepted | `PAYMENT_PENDING`, `CANCELLED` |
| `PAYMENT_PENDING` | Authorization in progress | `AUTHORIZED`, `PAYMENT_FAILED`, `CANCELLED` |
| `AUTHORIZED` | Payment authorized | `PREPARING`, `CANCELLED` |
| `PREPARING` | Warehouse work active | `READY_FOR_DELIVERY`, `PREPARATION_FAILED`, `CANCELLED` |
| `READY_FOR_DELIVERY` | Prepared for delivery creation/assignment | `OUT_FOR_DELIVERY`, `CANCELLED` |
| `OUT_FOR_DELIVERY` | Courier has collected Order | `DELIVERED`, `DELIVERY_FAILED` |
| `DELIVERED` | Handoff reported | `COMPLETED` |
| `COMPLETED` | Confirmed end state | None |
| `PAYMENT_FAILED` | Authorization definitively failed | `PAYMENT_PENDING`, `CANCELLED` |
| `PREPARATION_FAILED` | Preparation failed | `PREPARING`, `CANCELLED` |
| `DELIVERY_FAILED` | Delivery attempt/work failed | `READY_FOR_DELIVERY`, `CANCELLED` |
| `CANCELLED` | Fulfillment terminated | None |

Text flow: `CREATED -> PAYMENT_PENDING -> AUTHORIZED -> PREPARING -> READY_FOR_DELIVERY -> OUT_FOR_DELIVERY -> DELIVERED -> COMPLETED`; failure and cancellation branches are exactly those in the table.

## Payment Status
| Status | Meaning | Allowed next statuses |
|---|---|---|
| `PENDING` | Authorization is requested or its result is ambiguous and reconciliation is active | `AUTHORIZED`, `FAILED`, `CANCELLED` |
| `AUTHORIZED` | Provider confirmed authorization | `VOID_PENDING` |
| `VOID_PENDING` | Void was requested but is not yet definitive | `VOIDED`, `AUTHORIZED` |
| `FAILED` | Provider definitively rejected or permanently failed authorization | None |
| `VOIDED` | Provider definitively released the authorization | None |
| `CANCELLED` | Authorization work stopped before success | None |

`VOID_PENDING -> AUTHORIZED` is allowed only when provider reconciliation proves the void did not occur; it records the failed void attempt and leaves cancellation convergence incomplete. `FAILED`, `VOIDED`, and `CANCELLED` are terminal.

## Warehouse Preparation Status
| Status | Meaning | Allowed next statuses |
|---|---|---|
| `NOT_STARTED` | Authorized Order is known but preparation has not begun | `PREPARING`, `CANCELLED` |
| `PREPARING` | Warehouse Employee is actively verifying and packaging the Order | `READY`, `FAILED`, `CANCELLED` |
| `READY` | All preparation checks passed and package custody may transfer | None |
| `FAILED` | Preparation stopped with a recorded reason | `PREPARING`, `CANCELLED` |
| `CANCELLED` | Eligible preparation work was terminated | None |

`FAILED -> PREPARING` requires a new authorized retry attempt. `READY` is terminal for preparation; later Order cancellation is handled by a separate controlled disposition of the already prepared package and does not rewrite preparation as `CANCELLED`.

## Delivery Status
| Status | Meaning | Allowed next statuses |
|---|---|---|
| `CREATED` | Delivery exists for a prepared Order | `ASSIGNING`, `CANCELLED` |
| `ASSIGNING` | Courier selection/reservation is active | `ASSIGNED`, `ASSIGNMENT_FAILED`, `CANCELLED` |
| `ASSIGNED` | One Courier has an active offered Assignment | `ACCEPTED`, `ASSIGNING`, `CANCELLED` |
| `ACCEPTED` | Courier accepted and is committed | `PICKED_UP`, `ASSIGNING`, `CANCELLED` |
| `PICKED_UP` | Courier has custody of the prepared Order | `DELIVERED`, `FAILED` |
| `DELIVERED` | Courier recorded handoff to the Customer | `CONFIRMED` |
| `CONFIRMED` | Customer or authorized Support Operator confirmed receipt | `COMPLETED` |
| `COMPLETED` | Delivery workflow closed successfully | None |
| `ASSIGNMENT_FAILED` | Assignment attempts exhausted or cannot currently continue | `ASSIGNING`, `CANCELLED` |
| `FAILED` | Delivery after acceptance/pickup cannot continue normally | `ASSIGNING`, `CANCELLED` |
| `CANCELLED` | Eligible Delivery was terminated before pickup or by authorized recovery | None |

`ASSIGNED -> ASSIGNING` follows decline or expiry. `ACCEPTED -> ASSIGNING` is allowed only before pickup after the accepted Assignment is failed or cancelled and courier commitment is released. `FAILED -> ASSIGNING` requires physical custody to be resolved and an authorized recovery decision. Ordinary cancellation is forbidden from `PICKED_UP`, `DELIVERED`, `CONFIRMED`, and `COMPLETED`.

## Courier Status
| Status | Meaning | Allowed next statuses |
|---|---|---|
| `OFFLINE` | Courier is eligible but not offering availability | `AVAILABLE`, `SUSPENDED` |
| `AVAILABLE` | Courier may be considered for an Assignment | `RESERVED`, `OFFLINE`, `SUSPENDED` |
| `RESERVED` | Courier is temporarily reserved for one offered Assignment | `BUSY`, `AVAILABLE`, `SUSPENDED` |
| `BUSY` | Courier accepted an Assignment that has not terminated | `AVAILABLE`, `OFFLINE`, `SUSPENDED` |
| `SUSPENDED` | Courier is not eligible for work pending review | `OFFLINE` |

Reservation expiry, decline, or assignment failure moves `RESERVED -> AVAILABLE` unless the Courier requested offline status, in which case the owning service uses `OFFLINE`. Delivery termination releases `BUSY`; suspension may interrupt any non-suspended state but requires an explicit operational custody/reassignment procedure when the Courier is `BUSY`.

## Assignment Status
| Status | Meaning | Allowed next statuses |
|---|---|---|
| `OFFERED` | Time-bounded offer exists for one Courier | `ACCEPTED`, `DECLINED`, `EXPIRED`, `CANCELLED` |
| `ACCEPTED` | Offered Courier committed before expiry | `COMPLETED`, `FAILED`, `CANCELLED` |
| `DECLINED` | Courier rejected the offer | None |
| `EXPIRED` | Acceptance deadline passed without acceptance | None |
| `COMPLETED` | Associated Delivery work terminated successfully | None |
| `FAILED` | Accepted commitment could not continue | None |
| `CANCELLED` | Owning workflow closed the offer/commitment by policy | None |

`ACCEPTED -> CANCELLED` is permitted only before pickup. After pickup, an interrupted commitment becomes `FAILED` so custody remains explicit. A late acceptance received after expiry is rejected and cannot reopen the Assignment.

## Cross-Model Synchronization Rules
- Payment `AUTHORIZED` permits Order `PAYMENT_PENDING -> AUTHORIZED`; Payment failure permits Order `PAYMENT_PENDING -> PAYMENT_FAILED`.
- Preparation `PREPARING` permits Order `AUTHORIZED -> PREPARING`; preparation `READY` permits Order `PREPARING -> READY_FOR_DELIVERY`.
- Delivery `PICKED_UP` permits Order `READY_FOR_DELIVERY -> OUT_FOR_DELIVERY`; Delivery `DELIVERED` permits Order `OUT_FOR_DELIVERY -> DELIVERED`; Delivery `COMPLETED` permits Order `DELIVERED -> COMPLETED`.
- An Assignment `OFFERED` corresponds to Delivery `ASSIGNED`; Assignment `ACCEPTED` corresponds to Delivery `ACCEPTED` and Courier `BUSY` after reservation confirmation.
- Synchronization is event-driven and may lag. A receiving service applies a transition only if its current state admits it; otherwise it records a stale, duplicate, or conflicting event outcome for investigation.
- Same status text in different models is always qualified by model name; for example, Payment `AUTHORIZED` is distinct from Order `AUTHORIZED`.

## Forbidden Transition Reasons
Skipping prerequisites is forbidden because it bypasses authorization, custody, or evidence. Moving backward is forbidden because History preserves prior facts; recovery creates an allowed forward transition. Leaving terminal states is forbidden because finality is relied on by other services. A conflicting concurrent transition is rejected as stale.

## Related Documents
[business-rules.md](business-rules.md), [domain-model.md](domain-model.md), [error-handling.md](error-handling.md).
