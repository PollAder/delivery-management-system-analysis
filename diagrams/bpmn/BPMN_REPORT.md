# BPMN validation report

## Executive summary

The BPMN documentation set contains six BPMN 2.0 XML models with complete BPMN DI. It covers the six authoritative business processes BP-001 through BP-006 without introducing implementation-level databases, HTTP status codes, Kafka topics, application workers, provider callbacks, automatic Delivery confirmation, refund behavior, or undocumented statuses.

All six files are well-formed XML and import successfully through `bpmn-moddle` 9.0.4 with zero import warnings. Structural and semantic checks found no duplicate IDs, broken references, cross-pool sequence flows, same-pool message flows, unreachable activities, unintended dead ends, invalid boundary attachments, missing DI elements, or invalid traceability identifiers.

## BPMN version and inventory

- BPMN specification: BPMN 2.0.
- Model namespace: `http://www.omg.org/spec/BPMN/20100524/MODEL`.
- BPMN DI namespace: `http://www.omg.org/spec/BPMN/20100524/DI`.
- Process models: 6.

| File | Authoritative process | Main outcome |
|---|---|---|
| `order-fulfillment.bpmn` | BP-001 | Order completed or an explicit rejection/failure outcome |
| `order-cancellation.bpmn` | BP-002 | Order cancelled, rejected, or visibly pending compensation |
| `payment-reconciliation.bpmn` | BP-005 | Payment authorized, failed, or unresolved in `PENDING` |
| `courier-assignment.bpmn` | BP-003 | Courier assigned or Delivery assignment failed |
| `delivery-completion.bpmn` | BP-006 and BP-001 completion | Delivery and Order completed after explicit confirmation |
| `exception-handling.bpmn` | BP-004 | Recovered, duplicate ignored, business failure recorded, or unresolved |

## Element counts

| Element | Count |
|---|---:|
| Participants/pools | 18 |
| Lanes | 21 |
| User tasks | 13 |
| Service tasks | 34 |
| Business rule tasks | 5 |
| Send tasks | 6 |
| Receive tasks | 2 |
| Total tasks | 60 |
| Exclusive gateways | 20 |
| Event-based gateways | 1 |
| Parallel gateways | 0 |
| Start events | 6 |
| End events | 20 |
| Timer boundary events | 1 |
| Total flow events | 27 |
| Sequence flows | 117 |
| Message flows | 17 |

No parallel gateway was added because none was necessary to express the authoritative business decisions without suggesting distributed transaction coordination.

## Business-rule coverage

The BPMN documentation references 37 valid rules: BR-001 through BR-020 and BR-022 through BR-038. BR-021 concerns Address snapshot independence and is not a decision made by these six process flows; its invariant remains covered by the domain and database designs.

Every important exclusive or event-based decision contains BR or authoritative process documentation where a BR governs the outcome. Automated comparison with `.openspec/business-rules.md` found zero invalid BR identifiers.

## Status-transition coverage

The models document the following canonical transition families:

- Order: `CREATED -> PAYMENT_PENDING`, Payment/preparation/Delivery milestone convergence, `DELIVERED -> COMPLETED`, and eligible cancellation transitions.
- Payment: `PENDING -> AUTHORIZED`, `FAILED`, or `CANCELLED`; `AUTHORIZED -> VOID_PENDING -> VOIDED`; unresolved ambiguity remains `PENDING`.
- Warehouse preparation: `NOT_STARTED -> PREPARING -> READY`, `PREPARING -> FAILED`, and eligible cancellation; prepared-package cancellation preserves `READY`.
- Delivery: `CREATED`, assignment progression, `ACCEPTED -> PICKED_UP -> DELIVERED -> CONFIRMED -> COMPLETED`, failure, and eligible cancellation.
- Courier: `AVAILABLE -> RESERVED`, with release/reselection after rejection or expiry.
- Assignment: `OFFERED -> ACCEPTED`, `DECLINED`, `EXPIRED`, `FAILED`, or eligible `CANCELLED`.

No diagram shows a forbidden backward transition or exit from a terminal state. Duplicate confirmation returns the original outcome; invalid confirmation has no state effect. No automatic `DELIVERED -> CONFIRMED` transition exists.

## OpenAPI traceability

Ten existing operation IDs are referenced:

`acceptAssignment`, `completePreparation`, `confirmDelivery`, `createOrder`, `declineAssignment`, `reconcilePayment`, `recordDeliveryHandoff`, `recordDeliveryPickup`, `requestOrderCancellation`, and `startPreparation`.

Automated comparison with `api/openapi/openapi.yaml` found zero invalid operation references. HTTP status codes and transport mechanics are intentionally omitted from business process labels.

## AsyncAPI traceability

Twenty-six version `1.0` events are referenced:

`AssignmentAccepted`, `AssignmentCancelled`, `AssignmentDeclined`, `AssignmentExpired`, `AssignmentFailed`, `CourierAssigned`, `CourierReservationRejected`, `CourierReservationRequested`, `CourierReserved`, `DeliveryCancelled`, `DeliveryCompleted`, `DeliveryConfirmed`, `DeliveryCreated`, `DeliveryDelivered`, `DeliveryFailed`, `DeliveryPickedUp`, `OrderCancellationRequested`, `OrderCancelled`, `OrderCompleted`, `OrderCreated`, `OrderPreparationStarted`, `OrderPrepared`, `PaymentAuthorizationFailed`, `PaymentAuthorized`, `WarehousePreparationCancelled`, and `WarehousePreparationFailed`.

All names exist in AsyncAPI and the event catalog. Kafka topics and delivery implementation are not shown in the main business flows.

## Related sequence-diagram coverage

Every BPMN process maps to one or more validated sequence diagrams:

- Fulfillment maps to Order creation, warehouse preparation, Delivery/assignment, acceptance/pickup, and completion/confirmation.
- Cancellation maps to `order-cancellation.puml`.
- Payment reconciliation maps to `payment-reconciliation.puml`.
- Courier assignment maps to Delivery/assignment and Courier acceptance diagrams.
- Exception handling maps to Kafka duplicate processing, provider timeout/retry, and optimistic-concurrency conflict.

The BPMN set remains business-focused; sequence diagrams remain supporting technical traceability.

## XML validation results

| Check | Result |
|---|---|
| XML well-formedness | Pass: 6/6 using .NET XML parser |
| BPMN namespace correctness | Pass |
| `bpmn-moddle` import | Pass: 6/6 |
| Import warnings | 0 |
| Official BPMN XSD suite | Not executed; complete local schema suite unavailable |

No claim of official XSD certification is made.

## Semantic validation results

| Check | Result |
|---|---|
| Unique element IDs | Pass |
| Valid sequence `sourceRef`/`targetRef` | Pass |
| Lane references resolve | Pass |
| Message flows cross pool boundaries | Pass |
| Sequence flows remain inside the process pool | Pass |
| Diverging gateways have at least two branches | Pass |
| Start and end event coverage | Pass |
| Reachability from process start | Pass |
| Unintended dead-end activities | Pass |
| Boundary-event attachment | Pass |
| Invalid BR/OpenAPI/AsyncAPI references | 0 |

The Courier offer timer boundary event is attached to “Send courier offer” and placed on its lower boundary in BPMN DI.

## BPMN DI validation results

| Check | Result |
|---|---|
| `BPMNDiagram` and `BPMNPlane` present | Pass: 6/6 |
| Participant, lane, and flow-node shapes present | Pass |
| Sequence and message-flow edges present | Pass |
| At least two waypoints per edge | Pass |
| Participant dimensions readable | Pass |
| Boundary timer positioned on attached task | Pass |
| Rendered PNG/SVG files | 0 |

## Files created

- `diagrams/bpmn/order-fulfillment.bpmn`
- `diagrams/bpmn/order-cancellation.bpmn`
- `diagrams/bpmn/payment-reconciliation.bpmn`
- `diagrams/bpmn/courier-assignment.bpmn`
- `diagrams/bpmn/delivery-completion.bpmn`
- `diagrams/bpmn/exception-handling.bpmn`
- `diagrams/bpmn/README.md`
- `diagrams/bpmn/BPMN_REPORT.md`

## Files modified

None outside this newly created BPMN set. OpenSpec, contracts, SQL, ERDs, sequence diagrams, and other repository files were not modified.

## Assumptions

- “Delivery Management System” is the process-owner pool; canonical internal responsibilities are lanes rather than separate executable collaboration processes.
- Customer, Courier, external Payment Provider, Notification Management, and Support or Operations use separate black-box pools where message exchange matters.
- Straight message/sequence edges are sufficient semantic DI; individual modelers may reroute them visually on import.
- Reconciliation time limits and assignment attempt limits are bounded configuration, not fixed undocumented numbers.

## Warnings

- Official BPMN XSD validation was not run; successful `bpmn-moddle` import and explicit structural/semantic validation provide the available evidence.
- Bizagi compatibility may vary for DI routing and event-based gateway display because no Bizagi-specific extensions are included.
- The requested “unresolved terminal state” in Payment reconciliation is modeled as a process outcome while Payment itself remains canonical `PENDING`.
- Refund and provider-callback branches are absent because neither contract exists.

## Remaining risks

- A visual modeler may optimize or reroute straight DI edges, affecting appearance but not semantics.
- Future process, rule, status, OpenAPI, or AsyncAPI changes can make these derivative models stale.
- Exact operational thresholds and retention policies remain unresolved release gates.
- Expanded executable BPMN would require a separate architecture decision, engine semantics, error mappings, and deployment governance; these files are non-executable documentation.

## Recommended controls

1. Run XML parsing, `bpmn-moddle` import, reference/graph validation, and traceability checks in CI.
2. Import all six files into the selected modeling tool before publication and visually inspect vendor-specific routing.
3. Update OpenSpec first whenever process meaning changes, then update BPMN, sequence diagrams, and contracts together.
