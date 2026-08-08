# Assumptions and Decision Gates

## Confirmed Baseline Assumptions

- The repository is an educational system-analysis portfolio, not a deployed product.
- The upstream commerce channel authenticates/transports Order intent and fulfillment amount; Order Service creates the authoritative Order.
- Identifiers are opaque UUIDs and timestamps are UTC instants.
- Kafka delivery is at least once and consumers are idempotent.
- Services own separate logical PostgreSQL schemas and never use cross-service database access.
- Delivery completion requires explicit Customer or authorized Support Operator confirmation.
- Provider callbacks, refunds, settlement, inventory, route optimization, user interfaces, and physical infrastructure are outside scope.

## Pre-implementation Decision Gates

| Topic | Current position | Required decision/owner |
|---|---|---|
| Workload baseline | TBD — pre-implementation gate | Business Owner and architecture team approve NFR-015 dimensions |
| Retention/anonymization | TBD — pre-implementation gate | Business Owner, Compliance/Security Reviewer, and legal stakeholders under ADR-019 |
| Provider SLAs/quotas/capabilities | Unverified | Integration owners complete Payment, Notification, and Map assessments |
| Service teams/on-call | Unassigned in educational repository | Organization assigns accountable owners/runbooks/dashboards |
| Kafka serialization | Registry governance selected; format deferred | Platform decision and ADR update before implementation |
| Exceptional post-pickup recovery | Ordinary cancellation forbidden; exceptional policy incomplete | Business Owner defines explicit recovery rules before scope expansion |
| Multi-region topology | Not selected | Architecture/cost analysis and new ADR before deployment design |
| Identity/platform products | Capability requirements defined; products unselected | Security/platform decision before deployment |

## Authority

Assumptions remain distributed in their owning OpenSpec documents. This index aids navigation and does not override [OpenSpec](../.openspec/README.md) or the [remaining-risk register](../.openspec/REVIEW_REPORT.md).

