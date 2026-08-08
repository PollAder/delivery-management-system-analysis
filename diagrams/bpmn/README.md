# BPMN process documentation

## Purpose

This BPMN 2.0 set documents the business processes for fulfillment, cancellation, Payment reconciliation, Courier assignment, Delivery completion, and operational exception handling. OpenSpec is authoritative for process meaning, rules, roles, and statuses. The sequence diagrams provide supporting technical traceability but do not redefine these business processes.

## Diagram inventory

| Filename | Business process | Participants | Primary business rules | Primary statuses | Related sequence diagrams |
|---|---|---|---|---|---|
| [order-fulfillment.bpmn](order-fulfillment.bpmn) | BP-001 Fulfill an Order | Customer, Order Management, Payment Processing, Warehouse Operations, Delivery and Courier Management, External Payment Provider, Notification Management | BR-001–BR-003, BR-010–BR-020, BR-022, BR-024–BR-030 | Order `CREATED` through `COMPLETED`; Payment `PENDING`, `AUTHORIZED`, `FAILED`; preparation `NOT_STARTED`, `PREPARING`, `READY`, `FAILED`; Delivery and Assignment success/failure states | [Order creation](../sequence/order-creation-and-payment-authorization.puml), [warehouse preparation](../sequence/warehouse-preparation.puml), [Delivery and assignment](../sequence/delivery-creation-and-courier-assignment.puml) |
| [order-cancellation.bpmn](order-cancellation.bpmn) | BP-002 Cancel an Order | Customer or Support Operator, Order Management, Payment Processing, Warehouse Operations, Courier Assignment, Delivery Management, Notification Management | BR-004, BR-005, BR-023, BR-029, BR-032, BR-033, BR-037 | Eligible Order/Payment/preparation/Assignment/Delivery cancellation states; Payment `VOID_PENDING`, `VOIDED`; preparation may remain `READY` | [Order cancellation](../sequence/order-cancellation.puml) |
| [payment-reconciliation.bpmn](payment-reconciliation.bpmn) | BP-005 Reconcile an Ambiguous Payment | Support Operator, Payment Processing, External Payment Provider | BR-002, BR-022, BR-036 | Payment `PENDING`, `AUTHORIZED`, `FAILED` | [Payment reconciliation](../sequence/payment-reconciliation.puml) |
| [courier-assignment.bpmn](courier-assignment.bpmn) | BP-003 Reassign a Courier | Delivery Management, Courier Assignment, Courier Management, Courier | BR-010–BR-013, BR-024, BR-025, BR-030, BR-035 | Courier `AVAILABLE`, `RESERVED`; Assignment `OFFERED`, `ACCEPTED`, `DECLINED`, `EXPIRED`, `FAILED`; Delivery `ASSIGNMENT_FAILED` | [Delivery and assignment](../sequence/delivery-creation-and-courier-assignment.puml), [Courier acceptance](../sequence/courier-acceptance-and-pickup.puml) |
| [delivery-completion.bpmn](delivery-completion.bpmn) | BP-006 Confirm a Delivery and complete BP-001 | Courier, Customer, Delivery Management, Order and Notification Management | BR-006, BR-007, BR-009, BR-017, BR-026–BR-030, BR-033, BR-038 | Delivery `ACCEPTED`, `PICKED_UP`, `DELIVERED`, `CONFIRMED`, `COMPLETED`, `FAILED`; Order `DELIVERED`, `COMPLETED` | [Delivery completion](../sequence/delivery-completion-and-customer-confirmation.puml) |
| [exception-handling.bpmn](exception-handling.bpmn) | BP-004 Handle an Exception | Owning service, Support or Operations, business owner | BR-008, BR-009, BR-018, BR-031, BR-034, BR-036 | Preserves the canonical state owned by the affected process; no generic business status is invented | [Kafka duplicate processing](../sequence/kafka-duplicate-processing.puml), [provider timeout](../sequence/external-provider-timeout-and-retry.puml), [concurrency conflict](../sequence/optimistic-concurrency-conflict.puml) |

## Recommended reading order

1. Read the [OpenSpec entry point](../../.openspec/README.md), [business processes](../../.openspec/business-processes.md), [business rules](../../.openspec/business-rules.md), and [status models](../../.openspec/status-models.md).
2. Follow `order-fulfillment.bpmn` for the primary business journey.
3. Read Delivery completion and Courier assignment for the two detailed fulfillment subprocesses.
4. Read cancellation and Payment reconciliation for compensation and ambiguity.
5. Finish with exception handling for cross-process recovery governance.

## BPMN notation

- A participant is a BPMN pool. The Delivery Management System pool contains lanes for canonical internal responsibilities. Customer, Courier, Support or Operations, external providers, and Notification Management are separate pools where the process exchanges messages with them.
- User tasks require an authorized human action. Service tasks represent business-level automated work. Business rule tasks identify decisions governed by explicit BR references. Send and receive tasks represent business messages without exposing Kafka or HTTP implementation details.
- Sequence flows stay inside the Delivery Management System process pool. Message flows cross between the system process and an external participant pool.
- Exclusive gateways select one business outcome. The event-based gateway in Courier assignment waits for the Courier response. No parallel gateway is needed because the models emphasize business outcome convergence rather than implementation scheduling.
- Start events identify the business trigger; end events name explicit outcomes. The Courier offer uses a timer boundary event for server-time expiry.

## Traceability

Important tasks and gateways use BPMN `documentation` elements to reference:

- BR identifiers and canonical status transitions from OpenSpec.
- Existing OpenAPI operation IDs for synchronous interactions.
- Existing AsyncAPI event names and version `1.0`.
- Documented external integrations where no Delivery Management System OpenAPI operation exists.

Visible task names remain business-oriented. Technical identifiers stay in documentation metadata. The [OpenAPI contract](../../api/openapi/openapi.yaml), [AsyncAPI contract](../../api/asyncapi/asyncapi.yaml), and [event catalog](../../docs/event-catalog.md) remain authoritative for interaction contracts.

## Relationship to sequence diagrams

BPMN explains business responsibility, decisions, outcomes, compensation, and escalation. The [sequence set](../sequence/README.md) explains request metadata, service choreography, outbox/inbox behavior, and persistence boundaries supporting those processes. A BPMN task may therefore correspond to several technical sequence interactions without exposing those details in the business flow.

## Opening the files

Each `.bpmn` file contains BPMN 2.0 XML and BPMN DI shapes, edges, and waypoints. Open the files directly in Camunda Modeler or bpmn.io. Bizagi Modeler may import standards-compatible elements, although vendor-specific display differences are possible.

## Validation

The following checks were applied:

- XML well-formedness with the .NET XML parser.
- BPMN model import using `bpmn-moddle` 9.0.4.
- Unique IDs and valid `sourceRef`, `targetRef`, lane references, and boundary attachments.
- Sequence-flow containment, cross-pool message-flow semantics, gateway branches, reachability, and dead-end detection.
- BPMN DI shape/edge coverage and at least two waypoints per edge.
- BR, OpenAPI, AsyncAPI, status, filename, and relative-link checks.

An official complete BPMN XSD validation suite was not available locally; the report distinguishes import and structural validation from XSD validation.

## Known limitations

- Provider callbacks are excluded because OpenSpec explicitly uses query-based reconciliation.
- An unresolved Payment remains `PENDING`; no terminal manual-review status exists.
- Delivery remains `DELIVERED` until explicit Customer or authorized Support Operator confirmation; there is no automatic confirmation timer.
- Cancellation financial compensation is authorization voiding. No refund contract is defined.
- Exact retry counts, time limits, circuit thresholds, and operational escalation thresholds remain configuration decisions and are not invented.
- BPMN DI is deterministic and non-overlapping at the element level, but different modelers may route straight-line edges differently.
