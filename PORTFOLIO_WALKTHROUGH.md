# Delivery Management System — Portfolio Walkthrough

This route is designed for a 5–10 minute review. OpenSpec remains the source of truth; each linked artifact presents one analysis concern without requiring a full repository read.

## 1. Problem

The platform must coordinate an Order across independent Payment, warehouse, Courier, Assignment, Delivery, notification, and map responsibilities while handling retries, races, provider ambiguity, and eventual consistency.

- **Best artifact:** [Project overview](docs/project-overview.md)
- **Skill demonstrated:** framing a business problem, defining scope, and separating explicit constraints from missing implementation.

## 2. Requirements

Business objectives are translated into stakeholder-facing requirements, capability requirements, 38 canonical Business Rules, and 30 measurable NFRs. Unresolved targets are labeled as pre-implementation gates rather than invented.

- **Best artifacts:** [Business requirements](docs/business-requirements.md), [functional requirements](docs/functional-requirements.md), [NFR catalog](docs/non-functional-requirements.md)
- **Skill demonstrated:** requirements formalization, identifiers, preconditions/outcomes, measurable quality targets, and traceability.

## 3. Architecture

Eight bounded services own their state and communicate through versioned REST and Kafka choreography. No shared business database or distributed transaction exists; Order Service observes milestones but does not seize another service's authority.

- **Best artifacts:** [Architecture overview](docs/architecture-overview.md), [C4 Container diagram](diagrams/c4/container.puml), [ADR register](.openspec/decisions.md)
- **Skill demonstrated:** bounded-context design, ownership, trade-off analysis, synchronous/asynchronous boundary selection, and decision governance.

## 4. API Design

The OpenAPI 3.1 contract defines 34 operations with OAuth scopes, Request/Correlation IDs, idempotency, ETags, cursor pagination, validation, stable errors, and realistic examples.

- **Best artifacts:** [OpenAPI contract](api/openapi/openapi.yaml), [API design guide](docs/api-design.md), [HTTP/Postman examples](docs/api-examples.md)
- **Skill demonstrated:** REST resource modeling, HTTP semantics, security, error design, compatibility, concurrency, and executable contract examples.

## 5. Event-Driven Integration

AsyncAPI defines 32 producer-owned Kafka events across eight channel families. The event catalog explains meaning, consumers, Business Rules, aggregate keys, retry/dead-letter behavior, and examples.

- **Best artifacts:** [Event catalog](docs/event-catalog.md), [AsyncAPI contract](api/asyncapi/asyncapi.yaml), [duplicate-event scenario](examples/scenarios/kafka-duplicate-event.md)
- **Skill demonstrated:** event ownership, schema design, choreography, ordering, at-least-once delivery, idempotent consumption, replay, and trace context.

## 6. Data Model

The physical design contains eight exclusively owned PostgreSQL schemas and 42 tables. Local constraints and foreign keys protect owned invariants; cross-service UUIDs remain references verified through contracts and reconciliation.

- **Best artifacts:** [Domain model](docs/domain-model.md), [logical ERD](diagrams/erd/system-logical.puml), [database design](docs/database-design.md)
- **Skill demonstrated:** aggregate modeling, ownership, relational integrity, optimistic concurrency, immutable History, indexing, idempotency, outbox, and inbox design.

## 7. Business Processes

Six BPMN 2.0 models cover fulfillment, cancellation, Payment reconciliation, Courier Assignment, Delivery completion, and exception handling. They remain business-focused while sequence diagrams carry interaction mechanics.

- **Best artifacts:** [Process catalog](docs/business-processes.md), [BPMN index](diagrams/bpmn/README.md)
- **Skill demonstrated:** actor/lane responsibility, gateways, message flows, failure paths, outcomes, and process-to-rule traceability.

## 8. Interaction Scenarios

Sequence diagrams and eight end-to-end scenarios explain how REST commands, Kafka facts, local transactions, state transitions, providers, retries, and evidence interact.

- **Best artifacts:** [Sequence index](diagrams/sequence/README.md), [successful scenario](examples/scenarios/successful-order-to-delivery.md), [cancellation scenario](examples/scenarios/order-cancellation.md)
- **Skill demonstrated:** distributed interaction analysis, success/failure branching, contract traceability, and persistence effects.

## 9. Reliability Patterns

Safe retry and recovery use command Idempotency keys, Event ID inbox deduplication, transactional outbox, aggregate versions, `If-Match`, server-time expiry, bounded provider retry, dead-letter handling, replay controls, and reconciliation.

- **Best artifacts:** [Architecture overview](docs/architecture-overview.md), [idempotency/concurrency HTTP examples](examples/http/concurrency-and-idempotency.http), [Payment reconciliation sequence](diagrams/sequence/payment-reconciliation.puml)
- **Skill demonstrated:** ambiguity handling, race analysis, consistency safeguards, compensation, observability, and operational recovery.

## 10. Validation

The repository was audited across OpenSpec, contracts, SQL, models, examples, statuses, ownership, links, privacy, and navigation. Environmental limitations are disclosed rather than hidden.

- **Best artifacts:** [Final QA report](FINAL_QA_REPORT.md), [examples report](examples/EXAMPLES_REPORT.md), [release documentation](RELEASES.md)
- **Skill demonstrated:** quality assurance, cross-artifact consistency, evidence-based release decisions, and transparent risk reporting.

## Interview Discussion Topics

- Why event choreography was selected and what would justify a future orchestrator.
- How cancellation converges when Payment is authorized or preparation is already `READY`.
- Why Delivery creation and initial Courier Assignment are event-driven rather than REST commands.
- How Assignment acceptance competes safely with server-time expiry.
- Why Payment timeout remains `PENDING` and uses query-based reconciliation.
- How service-local History differs from logs and a central audit writer.
- How outbox/inbox and optimistic concurrency address different failure modes.
- Which decisions remain deliberately open before implementation: workload, retention, provider contracts, ownership, serialization, identity/platform, and topology.

For the full repository map, return to the [README](README.md).
