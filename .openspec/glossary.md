# Glossary

## Purpose
Provide the canonical vocabulary for all repository artifacts.

## Scope
Important business and technical terms. Entity details remain in [domain-model.md](domain-model.md).

## Assumptions
- Exact capitalization is used for named business concepts.
- Listed prohibited synonyms must not appear as substitutes in normative text.

## Terms
| Term | Definition | Synonyms | Usage notes |
|---|---|---|---|
| Assignment | A time-bounded offer and commitment linking one Courier to one Delivery. | Prohibited: job, dispatch | Use for the link, not the physical work. |
| Address | A structured delivery location supplied by a Customer and snapshotted for an Order. | Prohibited: location | “Location” is generic; use Address for the entity. |
| Administrator | Actor responsible for access and configuration governance. | Prohibited: admin in normative prose | Does not imply business override authority. |
| Authorization | Payment Provider decision reserving spending capacity. | Prohibited: charge, capture | No settlement is in scope. |
| Bounded context | Explicit boundary within which a domain model and vocabulary are consistent. | None | Maps to service ownership in this project. |
| Correlation ID | Identifier propagated across calls and events for one distributed business flow. | Prohibited: request ID | May span many requests. |
| Courier | Person eligible to execute a Delivery. | Prohibited: driver, rider | Transport mode is unspecified. |
| Customer | Person who creates and receives an Order. | Prohibited: buyer, user | “User” is only a generic security subject. |
| Dead-letter topic | Kafka destination for messages that cannot be processed after allowed retries. | Prohibited: error queue | Preserve diagnostic context. |
| Delivery | Managed movement of an Order from warehouse readiness to Customer confirmation. | Prohibited: shipment | Exactly one per Order in current scope. |
| Event | Immutable statement that a domain fact occurred. | Prohibited: command | Named in past tense. |
| Eventual consistency | Model in which cross-service state converges asynchronously. | None | Temporary lag is expected and observable. |
| History | Immutable audit record of a business-state change or significant action. | Prohibited: log | Application logs are not History. |
| Idempotency key | Client-supplied token that makes repeated equivalent commands produce one business effect. | Prohibited: request ID | Scoped to actor, operation, and retention window. |
| Order | Customer delivery intent and fulfillment snapshot coordinated by the system. | Prohibited: purchase | Commercial checkout is outside scope. |
| OrderItem | Immutable snapshot of an item and quantity included in an Order. | Prohibited: line item | Pricing is outside scope. |
| Payment | Record of authorization for an Order. | Prohibited: transaction | Provider references may identify external transactions. |
| PII | Information that identifies or can be linked to a person. | Personal data is acceptable only in privacy discussion | Minimize and protect it. |
| Request ID | Identifier for one inbound REST request. | Prohibited: correlation ID | A retry normally receives a new Request ID. |
| Support Operator | Actor who investigates and performs authorized corrective operations. | Prohibited: agent | All interventions require audit context. |
| Warehouse Employee | Actor who prepares an Order for collection. | Prohibited: picker | Preparation may contain several physical tasks. |
| Aggregate | Consistency boundary whose state is changed atomically by its owning service. | Prohibited: entity when the boundary is meant | Cross-service references do not form one aggregate. |
| Causation ID | Identifier of the request, command, or event that directly caused an event. | Prohibited: Correlation ID | Correlation groups a workflow; causation links one step. |
| Command | Request for an owning service to attempt a state change. | Prohibited: event | A command may be rejected and is named imperatively. |
| Delivery confirmation | Customer or authorized Support Operator evidence that a delivered Order was received. | Prohibited: completion | Confirmation precedes completion. |
| Fulfillment amount | Immutable amount and currency supplied by the upstream commerce channel for authorization. | Prohibited: Order price | Pricing calculation is outside scope. |
| Idempotent consumer | Consumer that can process the same event more than once with one business effect. | None | Deduplication alone does not replace invariant checks. |
| Optimistic concurrency | Version-based conflict control rejecting a write based on stale aggregate state. | Prohibited: locking | A caller refreshes before a new decision. |
| Preparation | Warehouse work that verifies, collects, and packages every OrderItem. | Prohibited: fulfillment when referring only to warehouse work | Its status is owned by Warehouse Service. |
| Terminal status | Status with no ordinary outgoing transition. | Prohibited: final when ambiguity is possible | Corrections append evidence; they do not rewrite history. |
| Upstream commerce channel | External customer-facing channel that authenticates the Customer and transports order intent and fulfillment amount. | Prohibited: Order Service | It does not create the authoritative Order. |

## Related Documents
[domain-model.md](domain-model.md), [status-models.md](status-models.md), [coding-conventions.md](coding-conventions.md).
