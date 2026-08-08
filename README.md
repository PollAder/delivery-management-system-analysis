# Delivery Management System Analysis

[![Lifecycle: Validated Design Baseline](https://img.shields.io/badge/lifecycle-validated%20design%20baseline-1f6feb)](FINAL_QA_REPORT.md)
[![Architecture: Microservices](https://img.shields.io/badge/architecture-microservices-6f42c1)](.openspec/architecture.md)
[![Source of Truth: OpenSpec](https://img.shields.io/badge/source%20of%20truth-OpenSpec-008672)](.openspec/README.md)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow)](LICENSE)

Portfolio system-analysis project modeling a delivery-management platform with microservice and event-driven architecture. It defines how an Order progresses from Customer intent through Payment authorization, warehouse preparation, Courier Assignment, Delivery, explicit Customer confirmation, and completion.

> **Educational disclaimer:** This repository is an educational portfolio project. It demonstrates production-oriented analysis, architecture governance, traceability, reliability, security, and documentation practices; it does not represent an operating commerce platform.

The repository goals are to establish a consistent business vocabulary, define bounded service and data ownership, document business processes and rules, govern status transitions, and provide traceable API, event, persistence, process, architecture, and example artifacts.

The business problem is the reliable coordination of fulfillment across independent actors, services, and external providers. Without explicit ownership and state rules, payment ambiguity, duplicate requests, concurrent actions, integration failures, and eventual consistency can lead to unsafe or untraceable outcomes.

Business objectives include reliable end-to-end coordination, controlled recovery, actor-appropriate visibility, duplicate-effect prevention, explicit audit evidence, and scalable asynchronous processing.

Key capabilities include:

- Order coordination and immutable fulfillment snapshots.
- Payment authorization, reconciliation, and cancellation compensation.
- Warehouse preparation and readiness control.
- Delivery creation, Courier reservation, Assignment, and acceptance.
- Pickup, handoff, Customer confirmation, and completion.
- Notification and map-provider integration.
- Idempotency, eventual consistency, audit History, security, and observability.

## Start Here

Review the project in this order:

1. [Portfolio walkthrough](PORTFOLIO_WALKTHROUGH.md) — guided 5–10 minute tour.
2. [Architecture overview](docs/architecture-overview.md) and [C4 Container diagram](diagrams/c4/container.puml).
3. [Business requirements](docs/business-requirements.md) and [Business Rules](docs/business-rules.md).
4. [OpenAPI 3.1 contract](api/openapi/openapi.yaml).
5. [AsyncAPI 3.0 contract](api/asyncapi/asyncapi.yaml) and [event catalog](docs/event-catalog.md).
6. [BPMN processes](diagrams/bpmn/README.md) and [sequence diagrams](diagrams/sequence/README.md).
7. [ERD set](diagrams/erd/README.md) and [database design](docs/database-design.md).
8. [End-to-end scenarios](examples/scenarios/) and [API examples](docs/api-examples.md).
9. [Final QA report](FINAL_QA_REPORT.md).

## Skills Demonstrated

- Business, functional, and non-functional requirements formalization.
- Domain modeling, bounded-context definition, and service/data ownership.
- REST resource, error, security, idempotency, pagination, and concurrency design.
- Kafka event ownership, schemas, choreography, retry, dead-letter, and replay design.
- PostgreSQL logical/physical modeling, integrity, indexing, History, outbox, and inbox design.
- BPMN 2.0, sequence, ERD, and C4 architecture modeling.
- Distributed consistency, failure recovery, observability, privacy, and security analysis.
- ADR governance and cross-artifact traceability.

## Artifact Matrix

| Artifact | Purpose | Format | Status | Link |
|---|---|---|---|---|
| OpenSpec | Business and architecture source of truth | Markdown | Complete | [.openspec/README.md](.openspec/README.md) |
| Public documentation | Reviewer-facing requirements and design summaries | Markdown | Complete | [docs/](docs/) |
| REST contract | 34 synchronous operations | OpenAPI 3.1 YAML | Validated | [openapi.yaml](api/openapi/openapi.yaml) |
| Event contract | 32 canonical Kafka events | AsyncAPI 3.0 YAML | Validated | [asyncapi.yaml](api/asyncapi/asyncapi.yaml) |
| Persistence design | Eight owned schemas and 42 tables | PostgreSQL SQL/Markdown | Static validation complete; live execution limitation documented | [database design](docs/database-design.md) |
| Business processes | Six primary process models | BPMN 2.0 XML | Validated | [BPMN index](diagrams/bpmn/README.md) |
| Interaction behavior | Success, failure, concurrency, and recovery flows | PlantUML sequence | Validated | [sequence index](diagrams/sequence/README.md) |
| Architecture views | Context, container, components, integration, deployment | PlantUML C4-style | Validated | [C4 index](diagrams/c4/README.md) |
| Data views | Conceptual, logical, physical, cross-service references | PlantUML ERD | Validated | [ERD index](diagrams/erd/README.md) |
| Contract examples | HTTP, cURL, Postman, events, scenarios | HTTP/JSON/Markdown | Validated | [API examples](docs/api-examples.md) |
| Quality audit | Cross-artifact and publication validation | Markdown | Complete | [FINAL_QA_REPORT.md](FINAL_QA_REPORT.md) |
| Portfolio release | Reviewer walkthrough, documentation completion, hygiene, and release assessment | Markdown | Complete | [PORTFOLIO_RELEASE_REPORT.md](PORTFOLIO_RELEASE_REPORT.md) |

## Contents

- [Repository Highlights](#repository-highlights)
- [Start Here](#start-here)
- [Skills Demonstrated](#skills-demonstrated)
- [Artifact Matrix](#artifact-matrix)
- [Architecture Overview](#architecture-overview)
- [Business Flow](#business-flow)
- [Repository Structure](#repository-structure)
- [Documentation Map](#documentation-map)
- [OpenSpec](#openspec)
- [Architecture Decisions](#architecture-decisions)
- [Artifact Completion](#artifact-completion)
- [Technology Stack](#technology-stack)
- [Roadmap](#roadmap)
- [Repository Navigation](#repository-navigation)
- [Contribution](#contribution)
- [Security](#security)
- [License](#license)

## Repository Highlights

| Highlight | Repository position |
|---|---|
| Microservice Architecture | Domain-aligned, independently deployable services with exclusive data ownership and no shared service database. |
| REST | Synchronous queries and commands follow governed resource, idempotency, concurrency, error, versioning, and security conventions. |
| Kafka | Asynchronous domain events support durable, decoupled workflow choreography with at-least-once delivery and idempotent consumers. |
| PostgreSQL | The approved default transactional datastore, owned independently by each service. |
| OpenAPI | A validated OpenAPI 3.1 contract defines 34 synchronous operations across all eight service boundaries. |
| BPMN | Six BPMN 2.0 models represent the authoritative business processes with complete diagram interchange data. |
| UML | Version-controlled PlantUML sources provide ERD, sequence, and C4 architecture views. |
| Event-driven Architecture | Owned domain facts coordinate fulfillment, cross-service convergence, cancellation, and recovery. |
| DDD-inspired service boundaries | Bounded contexts align Order, Payment, warehouse preparation, Delivery, Courier, Assignment, notification integration, and map integration responsibilities. |
| ADR | Binding Architecture Decision Records preserve rationale, alternatives, consequences, and change governance. |
| OpenSpec | The normative knowledge base and single source of truth for every future repository artifact. |

## Architecture Overview

The architecture uses domain-aligned microservices. REST provides immediate actor and service interactions where a synchronous acceptance or result is required. Kafka distributes immutable domain events across bounded contexts. Each service owns its state and History records; cross-service state converges asynchronously without distributed transactions or shared databases.

Order Service observes fulfillment milestones, while each owning service decides only the transitions for information it owns. Reliable publication, idempotent consumption, optimistic concurrency, correlation, tracing, retries, dead-letter handling, and reconciliation protect the distributed workflow.

The [C4 diagrams](diagrams/c4/README.md) provide context, container, component, integration, and logical deployment views. The authoritative narrative remains [.openspec/architecture.md](.openspec/architecture.md), with service responsibilities in [.openspec/microservices.md](.openspec/microservices.md) and binding decisions in [.openspec/decisions.md](.openspec/decisions.md).

## Business Flow

The primary business flow is:

> **Customer creates an Order**  
> ↓  
> **Payment is authorized**  
> ↓  
> **Warehouse prepares the Order**  
> ↓  
> **Delivery is created and a Courier is assigned**  
> ↓  
> **Courier accepts and performs the Delivery**  
> ↓  
> **Customer confirms receipt**  
> ↓  
> **Delivery and Order are completed**

Failure, cancellation, reassignment, reconciliation, duplicate, and concurrency behavior is governed by [.openspec/business-processes.md](.openspec/business-processes.md), [.openspec/business-rules.md](.openspec/business-rules.md), and [.openspec/status-models.md](.openspec/status-models.md).

## Repository Structure

| Directory | Purpose |
|---|---|
| [`docs/`](docs/) | Audience-focused business, architecture, security, and design documentation derived from OpenSpec. |
| [`api/`](api/) | Validated OpenAPI 3.1 and AsyncAPI 3.0 contracts with contract reports. |
| [`database/`](database/) | PostgreSQL 16+ service-owned SQL migrations, migration guidance, and schema/ERD reports. |
| [`diagrams/`](diagrams/) | ERD, sequence, BPMN, and C4 source models with validation reports. |
| [`examples/`](examples/) | Validated HTTP, cURL, Postman, Kafka-event, and end-to-end scenario examples. |
| [`.openspec/`](.openspec/) | Normative OpenSpec knowledge base and single source of truth. |
| [`.github/`](.github/) | Repository collaboration templates and GitHub-specific governance. |
| [`assets/`](assets/) | Shared images and other approved documentation assets. |

## Documentation Map

| Document | Purpose | Status | Link |
|---|---|---|---|
| OpenSpec Knowledge Base | Entry point, authority map, reading order, and maintenance rules. | Complete and normative | [.openspec/README.md](.openspec/README.md) |
| Project Overview | Project scope, value, deliverables, and reading path. | Complete | [docs/project-overview.md](docs/project-overview.md) |
| Business Requirements | Stakeholders, objectives, requirements, constraints, and success criteria. | Complete | [docs/business-requirements.md](docs/business-requirements.md) |
| Functional Requirements | Capability requirements with actor, precondition, outcome, and contract traceability. | Complete | [docs/functional-requirements.md](docs/functional-requirements.md) |
| Non-Functional Requirements | Reviewer-facing catalog of all 30 measurable NFRs and verification methods. | Complete | [docs/non-functional-requirements.md](docs/non-functional-requirements.md) |
| Architecture Overview | Service boundaries, communication, consistency, reliability, security, and observability. | Complete | [docs/architecture-overview.md](docs/architecture-overview.md) |
| Microservices | Eight-service ownership, persistence, REST, event, and integration catalog. | Complete | [docs/microservices.md](docs/microservices.md) |
| Business Processes | Six-process summary and links to BPMN and scenarios. | Complete | [docs/business-processes.md](docs/business-processes.md) |
| Business Rules | Readable catalog of BR-001 through BR-038. | Complete | [docs/business-rules.md](docs/business-rules.md) |
| Domain Model | Canonical entities, aggregates, ownership, and lifecycle evidence. | Complete | [docs/domain-model.md](docs/domain-model.md) |
| Status Models | Canonical status sets, flows, terminal states, and guards. | Complete | [docs/status-models.md](docs/status-models.md) |
| Integrations | REST, Kafka, provider, failure, ownership, and security boundaries. | Complete | [docs/integrations.md](docs/integrations.md) |
| API Design | REST conventions, errors, security, idempotency, and concurrency. | Complete | [docs/api-design.md](docs/api-design.md) |
| Database Design | PostgreSQL ownership, integrity, transactions, evolution, and operations. | Complete | [docs/database-design.md](docs/database-design.md) |
| Messaging | Kafka contracts, reliability, security, replay, and operations. | Complete | [docs/messaging.md](docs/messaging.md) |
| Security | Identity, authorization, data protection, privacy, audit, and provider controls. | Complete | [docs/security.md](docs/security.md) |
| Error Handling | REST, Kafka, and provider error behavior. | Complete | [docs/error-handling.md](docs/error-handling.md) |
| Acceptance Criteria | Design-baseline evidence and implementation acceptance gates. | Complete | [docs/acceptance-criteria.md](docs/acceptance-criteria.md) |
| Assumptions | Confirmed assumptions and governed pre-implementation decision gates. | Complete | [docs/assumptions.md](docs/assumptions.md) |
| Glossary | Reviewer guide to canonical terminology. | Complete | [docs/glossary.md](docs/glossary.md) |
| References | Authority order and primary artifact register. | Complete | [docs/references.md](docs/references.md) |
| OpenAPI Contract | Complete synchronous HTTP contract for all eight services. | Complete and validated | [api/openapi/openapi.yaml](api/openapi/openapi.yaml) |
| AsyncAPI Contract | Complete Kafka event contract and ownership model. | Complete and validated | [api/asyncapi/asyncapi.yaml](api/asyncapi/asyncapi.yaml) |
| Event Catalog | Event ownership, consumers, and Business Rule traceability. | Complete and validated | [docs/event-catalog.md](docs/event-catalog.md) |
| API Examples | HTTP-client, cURL, Postman, and scenario navigation. | Complete and validated | [docs/api-examples.md](docs/api-examples.md) |
| Final QA Report | Repository-wide consistency and release decision. | Final audit | [FINAL_QA_REPORT.md](FINAL_QA_REPORT.md) |

## OpenSpec

OpenSpec exists to prevent architectural drift, contradictory definitions, unsafe transitions, ambiguous ownership, and undocumented business logic. It is the authoritative specification for terminology, entities, services, Business Rules, statuses, REST conventions, Kafka conventions, security, non-functional requirements, and architecture decisions.

AI agents must read [.openspec/README.md](.openspec/README.md) and all relevant authority documents before analysis or change. They must preserve canonical terminology, identifiers, service and entity ownership, statuses, transitions, Business Rules, and ADRs. If a requested change conflicts with OpenSpec or exposes a gap, OpenSpec must be updated first. Tool-neutral instructions are provided in [AI_INSTRUCTIONS.md](AI_INSTRUCTIONS.md).

Developers and reviewers use OpenSpec to derive artifacts, establish traceability, validate decisions, and resolve conflicts. Derived documentation must reference OpenSpec rather than silently redefining it. Changes to architecture or business behavior begin in the concept-owning document and follow [.openspec/documentation-conventions.md](.openspec/documentation-conventions.md).

## Architecture Decisions

Architecture Decision Records document accepted choices, rationale, alternatives, and consequences. They prevent later artifacts from silently replacing foundational decisions and make architectural evolution reviewable.

Current decisions cover microservices, Kafka, REST, PostgreSQL, OpenAPI and PlantUML usage, idempotency, Correlation IDs, repository purpose, event choreography, outbox/inbox reliability, service-local History, schema governance, optimistic concurrency, API versioning, identity, observability, delivery confirmation, and retention governance.

Read the authoritative ADR register in [.openspec/decisions.md](.openspec/decisions.md).

## Artifact Completion

- [x] OpenAPI 3.1 contract and validation report.
- [x] AsyncAPI 3.0 contract, event catalog, and event examples.
- [x] Service-owned PostgreSQL 16+ SQL migrations and database design.
- [x] Conceptual, logical, physical, and inter-service ERD views.
- [x] Sequence diagrams for primary, failure, concurrency, and recovery flows.
- [x] C4 context, container, component, integration, and logical deployment views.
- [x] BPMN 2.0 business-process models.
- [x] Validated HTTP, cURL, Postman, event, and end-to-end scenario examples.
Swagger-based presentation is optional and is not part of the 1.0 design baseline; the OpenAPI YAML remains directly inspectable and tool-compatible.

## Technology Stack

| Technology or standard | Intended role | Governance status |
|---|---|---|
| Markdown | Normative and explanatory repository documentation. | In use |
| OpenAPI 3.1 | Synchronous REST contract. | In use and validated |
| PostgreSQL | Default service-owned transactional datastore. | Approved by ADR-004 |
| Kafka | Asynchronous domain-event communication. | Approved by ADR-002 |
| PlantUML | Version-controlled ERD, sequence, and C4 diagram sources. | In use under ADR-006 |
| BPMN 2.0 | Business-process models with BPMN DI. | In use for non-executable documentation |
| GitHub | Repository collaboration, review, and governance surface. | Prepared |

## Roadmap

**Current phase:** Phase 7 repository-wide validation is complete. The design baseline is portfolio-ready subject to the non-blocking limitations and external implementation release gates in [FINAL_QA_REPORT.md](FINAL_QA_REPORT.md).

**Completed:**

- [x] Phase 1 — OpenSpec knowledge base.
- [x] Formal OpenSpec architecture review and consistency audit.
- [x] Repository directory, governance, and documentation foundation.
- [x] Phase 2 — Documentation foundation and audience-facing design narratives.
- [x] Phase 3 — OpenAPI contract.
- [x] Phase 4 — PostgreSQL persistence design.
- [x] Phase 5 — ERD, sequence, BPMN, and C4 diagrams.
- [x] Phase 6 — HTTP, Postman, event, and scenario examples.
- [x] Phase 7 — Final cross-artifact validation.

**Upcoming:**

Implementation and deployment decisions remain outside this analysis repository. Before production implementation, close the release gates for live PostgreSQL execution, capacity baselines, retention policy, identity/platform selection, and provider-specific validation.

The normative phase definitions and exit criteria are in [.openspec/roadmap.md](.openspec/roadmap.md). Outstanding pre-implementation risks are recorded in [.openspec/REVIEW_REPORT.md](.openspec/REVIEW_REPORT.md).

## Repository Navigation

Start with the source of truth and move outward to derived artifacts:

1. **OpenSpec:** Read [.openspec/README.md](.openspec/README.md), then follow its authority-based reading order.
2. **Business Documentation:** Continue through [`docs/`](docs/), beginning with [docs/project-overview.md](docs/project-overview.md), [docs/business-requirements.md](docs/business-requirements.md), and [docs/business-processes.md](docs/business-processes.md).
3. **API:** Use [`api/`](api/) only after reviewing [.openspec/api-guidelines.md](.openspec/api-guidelines.md), [.openspec/error-handling.md](.openspec/error-handling.md), and applicable security rules.
4. **Database:** Use [`database/`](database/) only after reviewing [.openspec/database-guidelines.md](.openspec/database-guidelines.md), entity ownership, and ADR-004.
5. **Diagrams:** Use [`diagrams/`](diagrams/) only after reviewing [.openspec/architecture.md](.openspec/architecture.md), [.openspec/status-models.md](.openspec/status-models.md), and ADR-006.
6. **Examples:** Use [docs/api-examples.md](docs/api-examples.md) for the portfolio walkthrough, then inspect [`examples/`](examples/) against OpenAPI and AsyncAPI.

## Contribution

Contributions must preserve OpenSpec authority, canonical terminology, traceability, ownership, and status rules. Review the workflow and quality expectations in [CONTRIBUTING.md](CONTRIBUTING.md) before proposing a change.

## Security

Do not report suspected vulnerabilities through public issues or pull requests. Follow the private reporting and coordination guidance in [SECURITY.md](SECURITY.md). Authoritative security and privacy requirements are defined in [.openspec/security.md](.openspec/security.md).

## License

This repository is available under the [MIT License](LICENSE).
