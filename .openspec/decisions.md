# Architecture Decisions

## Purpose
Record binding architecture decisions and their consequences.

## Scope
Initial ADRs governing architecture and future artifact choices.

## Assumptions
- Each decision is accepted for the intended educational system until superseded.
- Mentioning future artifact technology does not create that artifact in OpenSpec.

## ADR-001 — Microservices
**Status:** Accepted. **Decision:** use domain-aligned independently deployable services with exclusive data ownership. **Rationale:** demonstrates bounded contexts and independent scaling. **Consequences:** distributed complexity, eventual consistency, and stronger observability/idempotency are mandatory.

## ADR-002 — Kafka
**Status:** Accepted. **Decision:** use Kafka for asynchronous domain-event communication. **Rationale:** decoupling, durable high-throughput distribution, and replay support. **Consequences:** schema governance, ordering keys, duplicate handling, retries, and dead-letter operations are required.

## ADR-003 — REST
**Status:** Accepted. **Decision:** use HTTP REST for synchronous service and actor interactions. **Rationale:** widely understood resource semantics and tooling. **Consequences:** versioning, idempotency, error, timeout, and correlation conventions are mandatory.

## ADR-004 — PostgreSQL
**Status:** Accepted. **Decision:** use PostgreSQL as the default service-owned transactional datastore. **Rationale:** transactional integrity and mature operational ecosystem. **Consequences:** no shared database; each service evolves its own physical schema.

## ADR-005 — OpenAPI
**Status:** Accepted for future Phase 3. **Decision:** describe future REST contracts with OpenAPI. **Rationale:** machine validation and documentation generation. **Consequences:** contracts must derive from OpenSpec; no OpenAPI is created in Phase 1.

## ADR-006 — PlantUML
**Status:** Accepted for future Phase 5. **Decision:** use PlantUML for future version-controlled diagrams. **Rationale:** reproducible textual diagram sources. **Consequences:** diagrams remain derivative; no PlantUML or diagrams are created in Phase 1.

## ADR-007 — Idempotency
**Status:** Accepted. **Decision:** require idempotent command and event processing wherever retries can duplicate effects. **Rationale:** at-least-once delivery and network ambiguity are unavoidable. **Consequences:** keys, deduplication retention, payload conflict checks, and original-outcome replay are designed explicitly.

## ADR-008 — Correlation IDs
**Status:** Accepted. **Decision:** propagate a Correlation ID through every distributed workflow while retaining distinct Request and event IDs. **Rationale:** operational reconstruction and support. **Consequences:** APIs, events, logs, traces, and relevant History carry it.

## ADR-009 — Educational Repository
**Status:** Accepted. **Decision:** optimize artifacts for explainability, traceability, and production-oriented learning rather than immediate deployment. **Rationale:** portfolio purpose. **Consequences:** assumptions and tradeoffs are explicit; correctness and consistency take precedence over breadth.

## ADR-010 — Event Choreography for Fulfillment
**Status:** Accepted. **Decision:** coordinate the current fulfillment flow through owned domain events, with Order Service observing milestones and no central workflow orchestrator. **Rationale:** preserves bounded-context ownership and demonstrates asynchronous collaboration. **Alternatives considered:** central orchestration, synchronous call chain. **Consequences:** event ownership, cross-model synchronization, cancellation convergence, stale-event handling, and operational reconciliation must be explicit. A future orchestrator requires a superseding ADR.

## ADR-011 — Transactional Outbox and Idempotent Inbox
**Status:** Accepted. **Decision:** use a transactional outbox or equivalent atomic publication guarantee in producers and durable inbox/deduplication plus invariant checks in consumers. **Rationale:** database commits and Kafka publication cannot form one distributed transaction. **Alternatives considered:** direct best-effort publish, distributed transaction. **Consequences:** outbox lag, stuck records, deduplication retention, replay, and reconciliation are monitored and capacity-planned.

## ADR-012 — Service-Local History
**Status:** Accepted. **Decision:** each service owns immutable History for its owned aggregates; no centralized History writer or shared audit database is used. **Rationale:** preserves data ownership and transactional audit consistency. **Alternatives considered:** central audit service, shared database. **Consequences:** cross-service support views are non-authoritative projections and correlation/retention conventions are mandatory.

## ADR-013 — Schema Registry and Compatibility Enforcement
**Status:** Accepted. **Decision:** register Kafka event schemas and enforce declared compatibility in delivery pipelines. **Rationale:** independent producer/consumer deployment requires machine-checked evolution. **Alternatives considered:** documentation-only schemas, ungoverned JSON. **Consequences:** event ownership, semantic compatibility review, version migration, and schema availability procedures are required; concrete serialization format is deferred.

## ADR-014 — Optimistic Concurrency
**Status:** Accepted. **Decision:** protect aggregate state changes with versions and explicit REST preconditions where races matter. **Rationale:** cancellation, pickup, acceptance, expiry, and confirmation have mutually exclusive outcomes. **Alternatives considered:** last-write-wins, cross-service locking. **Consequences:** stale writes fail without side effects, clients refresh, and events carry aggregate versions.

## ADR-015 — API Major Version in URI
**Status:** Accepted. **Decision:** carry the REST major version consistently in the URI and evolve compatible changes within it. **Rationale:** clear routing, observability, and client support for an educational multi-service repository. **Alternatives considered:** header/media-type versioning. **Consequences:** deprecation windows and parallel major versions consume capacity; endpoint naming remains resource-oriented.

## ADR-016 — Workload and Human Identity Separation
**Status:** Accepted. **Decision:** use distinct workload identities for services and standards-based short-lived human identity tokens; preserve both identities for delegated actions. **Rationale:** least privilege and audit attribution. **Alternatives considered:** shared service credentials, network-only trust. **Consequences:** identity lifecycle, token validation, rotation, MFA for privileged roles, and service-to-service authorization are platform requirements.

## ADR-017 — OpenTelemetry-Compatible Observability
**Status:** Accepted. **Decision:** use vendor-neutral structured telemetry compatible with OpenTelemetry concepts for traces, metrics, and context propagation. **Rationale:** distributed workflows require portable end-to-end diagnosis. **Alternatives considered:** log-only troubleshooting, vendor-specific instrumentation. **Consequences:** Correlation ID remains a business-flow attribute while trace/span IDs retain tracing semantics; sampling must preserve errors and privileged actions.

## ADR-018 — No Automatic Delivery Confirmation
**Status:** Accepted. **Decision:** a Delivery remains `DELIVERED` until the Customer or an authorized Support Operator confirms it; elapsed time alone does not confirm or complete it. **Rationale:** the stated business flow requires explicit Customer confirmation and disputes need evidence. **Alternatives considered:** automatic confirmation after a timeout. **Consequences:** reminders, aging monitoring, and Support review are required; any auto-confirmation policy needs a superseding ADR and business-rule change.

## ADR-019 — Explicit Retention Before Production Data
**Status:** Accepted. **Decision:** production-like personal or operational data cannot be introduced until retention and anonymization periods are approved for every storage class. **Rationale:** storage spans service databases, Kafka, telemetry, backups, caches, and dead-letter records. **Alternatives considered:** indefinite default retention. **Consequences:** retention configuration and evidence are release gates; exact durations remain a Business Owner, Compliance/Security Reviewer, and legal decision.

## Related Documents
[architecture.md](architecture.md), [roadmap.md](roadmap.md), [documentation-conventions.md](documentation-conventions.md).
