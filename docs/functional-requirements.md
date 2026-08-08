# Functional Requirements

## Purpose

Present the major required behaviors by bounded context without reproducing the complete API or event contracts.

## Capability Catalog

| Capability | Actor / initiator | Preconditions | Expected outcome | Rules and contracts |
|---|---|---|---|---|
| Create an Order | Customer through upstream commerce channel | Authenticated Customer; valid serviceable Address; valid OrderItems and fulfillment amount; unique key | One immutable Order snapshot and `OrderCreated` | BR-009, BR-019–BR-020; `createOrder` |
| Query and cancel an Order | Customer or authorized Support Operator | Resource authorization; current version for cancellation; Delivery before `PICKED_UP` for ordinary Customer cancellation | Current Order view or accepted cancellation convergence | BR-004–BR-005, BR-023, BR-032, BR-037; `getOrder`, `requestOrderCancellation` |
| Authorize Payment and publish a definitive result | `OrderCreated` consumer | One Order; provider idempotency identity | Payment remains `PENDING` while ambiguous, then becomes `AUTHORIZED` or `FAILED` | BR-001–BR-003, BR-022; Payment events |
| Reconcile ambiguous Payment | Authorized Support Operator/system policy | Payment `PENDING`; current version; new attempt identity | Definitive existing Payment fact or visibly unresolved `PENDING` | BR-002, BR-022, BR-036; `reconcilePayment` |
| Start and complete preparation | Warehouse Employee | Payment `AUTHORIZED`; complete item and packaging checks | preparation `READY` and `OrderPrepared`, or recorded failure | BR-001, BR-014–BR-016; preparation operations/events |
| Create Delivery after readiness | `OrderPrepared` consumer | Trusted event; no existing Delivery for Order | Exactly one Delivery and `DeliveryCreated` | BR-016, BR-030–BR-031 |
| Reserve and offer an eligible Courier | `DeliveryCreated` / Assignment Service | Courier `AVAILABLE`; no active Assignment | Courier `RESERVED`; one `OFFERED` Assignment | BR-010–BR-013, BR-024–BR-025; Assignment/Courier events |
| Accept or decline an Assignment | Offered Courier | Correct Courier; `OFFERED`; before server expiry; current version | Assignment `ACCEPTED` or `DECLINED`; Courier commitment converges | BR-012–BR-013, BR-024; `acceptAssignment`, `declineAssignment` |
| Record pickup and handoff | Committed Courier | Accepted Assignment, preparation `READY`, current Delivery version | Delivery `PICKED_UP`, then `DELIVERED`, with evidence | BR-026–BR-027; `recordDeliveryPickup`, `recordDeliveryHandoff` |
| Confirm and complete Delivery | Customer or authorized Support Operator | Delivery `DELIVERED`; evidence; current version | Delivery `CONFIRMED -> COMPLETED`; Order `COMPLETED` | BR-006–BR-007, BR-017, BR-028, BR-038; `confirmDelivery` |
| Deliver notifications independently | Business-event consumer | Relevant owned event | Attempt recorded; failures visible/retryable without rollback | BR-033–BR-034; notification operations/event |
| Isolate Map Provider requests | Authorized workload | Valid geocoding or route-estimate input | Fresh provider result or classified failure; no fabricated business truth | BR-009, BR-034–BR-035; `geocodeAddress`, `estimateRoute` |
| Enforce duplicate and concurrency safety | Every command/event processor | Idempotency/event identity and current aggregate version | Original result replayed or stale/mismatched work rejected without side effects | BR-009, BR-024, BR-029–BR-031 |

## Cross-cutting behavior

Every transition must be allowed by the [status models](status-models.md), recorded in service-local History where applicable, and correlated through Request ID, Correlation ID, causation identity, logs, traces, outbox, and inbox evidence.

## References

[Business processes](business-processes.md) · [OpenAPI](../api/openapi/openapi.yaml) · [AsyncAPI](../api/asyncapi/asyncapi.yaml) · [End-to-end scenarios](../examples/scenarios/)
