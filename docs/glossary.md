# Glossary Guide

The authoritative definitions, capitalization rules, and prohibited synonyms are maintained in the [OpenSpec glossary](../.openspec/glossary.md). Reviewers should know these core distinctions:

| Term | Reviewer shorthand |
|---|---|
| Order | Customer delivery intent and immutable fulfillment snapshot; not a purchase/pricing object |
| Payment | Authorization record only; not settlement, charge, or refund |
| Delivery | Managed movement through explicit Customer confirmation; not a generic shipment |
| Assignment | Time-bounded offer/commitment linking one Courier and one Delivery |
| Preparation | Warehouse verification and packaging work |
| History | Immutable service-local business evidence; not application logging |
| Correlation ID | Identifier spanning a distributed business flow |
| Request ID | Identifier for one inbound REST request |
| Causation ID | Identifier of the direct request/event cause |
| Idempotency key | Client token making equivalent command retries produce one effect |
| Optimistic concurrency | Version-based stale-write rejection without cross-service locking |
| Event | Immutable statement that an owned fact occurred; not a command |
| Command | Request for an owning service to attempt a state change |
| Terminal status | Status with no ordinary outgoing transition |

Canonical names—including Customer, Courier, Warehouse Employee, Support Operator, Administrator, OrderItem, Delivery confirmation, and upstream commerce channel—must be preserved across all artifacts.

See the [domain model](domain-model.md), [status models](status-models.md), and [naming conventions](../.openspec/coding-conventions.md).

