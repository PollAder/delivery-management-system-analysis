# Business Processes

## Process Catalog

| ID | Process | Initiator | Outcome | Principal failure/recovery concerns | Best model |
|---|---|---|---|---|---|
| `BP-001` | Order fulfillment | Customer Order intent | Order and Delivery completed after explicit confirmation | validation, Payment ambiguity/failure, preparation failure, Assignment expiry, custody, delayed confirmation | [Order fulfillment BPMN](../diagrams/bpmn/order-fulfillment.bpmn) |
| `BP-002` | Order cancellation | Customer or authorized Support Operator | Eligible work converges to cancellation after required Payment/warehouse handling | pickup race, void ambiguity, prepared-package disposition | [Cancellation BPMN](../diagrams/bpmn/order-cancellation.bpmn) |
| `BP-003` | Courier assignment and reassignment | `DeliveryCreated` fact | One eligible Courier is offered and accepts, or attempts fail visibly | reservation rejection, decline, expiry, candidate exhaustion | [Assignment BPMN](../diagrams/bpmn/courier-assignment.bpmn) |
| `BP-004` | Exception handling and recovery | Detected technical/business exception | Recovered workflow or documented unresolved incident | duplicate/stale events, provider outage, dead letter, replay, notification independence | [Exception BPMN](../diagrams/bpmn/exception-handling.bpmn) |
| `BP-005` | Payment reconciliation | Ambiguous Payment Provider result | Definitive Payment outcome or visible `PENDING` state | contradictory/missing provider record, continued outage | [Reconciliation BPMN](../diagrams/bpmn/payment-reconciliation.bpmn) |
| `BP-006` | Delivery confirmation and completion | Customer or authorized Support Operator | Delivery `CONFIRMED -> COMPLETED`; Order `COMPLETED` | wrong actor, missing evidence, stale version, delayed confirmation | [Completion BPMN](../diagrams/bpmn/delivery-completion.bpmn) |

## End-to-End Flow

`Customer Order intent -> Payment authorization -> preparation -> Delivery creation -> Courier reservation/Assignment -> acceptance -> pickup -> handoff -> confirmation -> completion`

The straight-through flow is not a synchronous call chain. REST accepts actor commands; Kafka communicates owned facts; each service updates only its local state. Cancellation and recovery converge through the same ownership boundaries.

## Scenario Coverage

The [sequence diagram index](../diagrams/sequence/README.md) explains technical interaction order. The [end-to-end examples](../examples/scenarios/) cover success, Payment failure, cancellation, Assignment expiry, duplicate request/event, optimistic concurrency, and Payment reconciliation.

## Authority

Detailed preconditions, steps, outputs, and failure semantics remain in [OpenSpec business processes](../.openspec/business-processes.md) and [Business Rules](business-rules.md).

