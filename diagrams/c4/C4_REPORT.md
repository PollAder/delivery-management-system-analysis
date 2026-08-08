# C4 architecture validation report

## Executive summary

The C4 set contains 12 PlantUML diagrams: one System Context, one Container view, one Integration Landscape, one logical Deployment Overview, and eight component diagrams covering every canonical microservice. The diagrams preserve the documented microservice boundaries, event choreography, REST dependencies, five external systems, and eight exclusively owned PostgreSQL schemas.

PlantUML 1.2024.8 parsed all 12 files successfully. Structural checks found no duplicate aliases, missing relationship endpoints, or duplicate relationship declarations. Static semantic checks found no missing canonical service, shared database implication, direct cross-service database access, invalid provider, or invalid OpenAPI/AsyncAPI/ADR traceability reference. No source contradiction was discovered.

## Diagram inventory

| View | Files | Primary result |
|---|---:|---|
| System Context | 1 | Five human actors, one system, five documented external systems |
| Container | 1 | Eight services, Kafka, eight owned schemas, principal ingress/provider/service relationships |
| Component | 8 | 64 technology-neutral logical components across all canonical services |
| Integration Landscape | 1 | REST/provider dependencies and eight grouped Kafka event families |
| Logical Deployment | 1 | Generic trust, application, messaging, PostgreSQL, and provider boundaries |

## System Context metrics

- Human actors: 5 — Customer, Courier, Warehouse Employee, Support Operator, Administrator.
- System: 1 — Delivery Management System.
- External systems: 5 — Upstream commerce channel, trusted Identity Provider, Payment Provider, Notification Service, Map Provider.
- Business relationships: 11.
- Internal services shown: 0, as required for C4 Level 1.

## Container metrics

- Canonical services: 8.
- Messaging containers: 1 logical Kafka platform.
- Owned persistence containers: 8.
- Solid relationship declarations: 22.
- Asynchronous relationship declarations: 8.
- Shared business databases: 0.
- API Gateway: 0; none is documented.

## Component metrics

| Service | Logical components | Solid connections | Asynchronous connections |
|---|---:|---:|---:|
| Order Service | 8 | 11 | 2 |
| Payment Service | 9 | 13 | 2 |
| Warehouse Service | 7 | 9 | 2 |
| Delivery Service | 9 | 12 | 2 |
| Courier Service | 8 | 14 | 2 |
| Assignment Service | 9 | 15 | 2 |
| Notification Adapter Service | 7 | 10 | 2 |
| Map Adapter Service | 7 | 11 | 1 |
| **Total** | **64** | **95** | **15** |

The adapter diagrams are deliberately simpler than core domain services. Components describe documented responsibilities, not assumed frameworks, packages, classes, CQRS, or architectural patterns.

## Integration metrics

- Services represented: 8.
- Human ingress actors: 4 in the landscape view.
- External systems: 5.
- Major synchronous relationship declarations: 17.
- Grouped asynchronous event-family relationships: 8.
- One-arrow-per-event expansion: avoided.
- Synchronous Order-to-Payment/Warehouse/Delivery fulfillment chain: absent by design.

## Deployment metrics

- Logical environment/boundary groups: Client Environment, Delivery Management System trust boundary, Application Runtime, Messaging Platform, PostgreSQL Platform, External Provider Environment.
- Services in logical Application Runtime: 8.
- Logical Kafka platform: 1.
- PostgreSQL schemas: 8.
- Solid deployment communication declarations: 13.
- Asynchronous deployment communication declarations: 1.
- Physical cloud/network/compute choices invented: 0.

## Aggregate relationship metrics

- Total diagrams: 12.
- Component diagrams: 8.
- Canonical services represented: 8 of 8.
- Solid/synchronous relationship declarations: 158 total — 63 across the four portfolio-level diagrams and 95 inside component views.
- Dashed/asynchronous relationship declarations: 32 total — 17 across portfolio-level diagrams and 15 inside component views.
- External systems represented: 5.
- Databases/schemas represented: 8 exclusively owned schemas.
- Validation errors: 0.
- Validation warnings: 2.

Solid arrows inside component diagrams include internal responsibility delegation and persistence access; they are not all network calls. The Integration Landscape is the authoritative quick count for major synchronous integrations.

## Service coverage

All canonical services appear in the Container, Integration Landscape, Deployment Overview, and one dedicated component diagram:

Order Service, Payment Service, Warehouse Service, Delivery Service, Courier Service, Assignment Service, Notification Adapter Service, and Map Adapter Service.

The Courier/Assignment ownership boundary is explicit: Courier Service owns Courier availability, reservation, and commitment; Assignment Service owns Assignment offers, acceptance, decline, expiry, failure, cancellation, and reassignment.

## External system coverage

| External system | Authority | Coverage |
|---|---|---|
| Upstream commerce channel | OpenSpec glossary | System Context, Container, Integration Landscape |
| Trusted Identity Provider | OpenSpec security | Context/integration/deployment; approach marked unspecified |
| Payment Provider | OpenSpec integrations | All macro views and Payment component |
| Notification Service | OpenSpec integrations | All macro views and Notification Adapter component |
| Map Provider | OpenSpec integrations | All macro views and Map Adapter component |

No unsupported callback system or API Gateway is shown.

## Database ownership validation

The following one-to-one mappings match the database design and schema report:

`Order Service -> order_service`, `Payment Service -> payment_service`, `Warehouse Service -> warehouse_service`, `Delivery Service -> delivery_service`, `Courier Service -> courier_service`, `Assignment Service -> assignment_service`, `Notification Adapter Service -> notification_adapter_service`, and `Map Adapter Service -> map_adapter_service`.

Validation results:

- Missing owner: 0.
- Duplicate owner: 0.
- Shared business database: 0.
- Service-to-service database access: 0.
- Cross-service database relationship: 0.

## OpenAPI traceability

All 34 OpenAPI operation IDs are referenced across service component comments; the Integration Landscape highlights the principal state-changing and integration-facing operations. Synchronous external-provider arrows trace to OpenSpec integrations rather than invented OpenAPI operations. Static comparison found zero invalid operation IDs.

## AsyncAPI traceability

All 32 canonical event names are referenced across component comments. Macro diagrams group them into Order, Payment, preparation, Delivery, Courier, Assignment, notification, and map event families. Static comparison with AsyncAPI and the event catalog found zero invalid event names.

## OpenSpec traceability

Every service diagram cites its canonical microservices/domain responsibility. Macro views cite architecture, microservices, integrations, security, and NFR authorities. No undocumented service, core entity owner, provider, or synchronous workflow dependency was introduced.

## ADR traceability

Fifteen accepted ADRs are referenced: ADR-001 through ADR-004, ADR-007, and ADR-010 through ADR-019. These cover microservices, Kafka, REST, PostgreSQL, idempotency, choreography, outbox/inbox, service-local History, schema compatibility, concurrency, URI versioning, identity separation, observability, no automatic confirmation, and retention governance. Static comparison found zero invalid ADR identifiers.

## PlantUML validation

- Parser: PlantUML 1.2024.8 `-syntax` and `-checkonly`.
- Files parsed: 12.
- Syntax errors: 0.
- External include dependencies: 0.
- Duplicate aliases within a file: 0.
- Missing relationship endpoints: 0.
- Duplicate relationship declarations: 0.
- Rendered PNG/SVG files: 0.

The set uses validation-safe native PlantUML shapes with C4 abstraction semantics. A dedicated C4-PlantUML semantic validator was not used because no external macro library is included.

## Markdown validation

All relative links in `README.md` and this report resolve. Required filenames are present, use lowercase kebab case, and remain inside `diagrams/c4`.

## Portfolio quality review

### Technical recruiter

The System Context communicates the problem boundary, actors, and providers in approximately one minute. The Container view makes the eight-service scope and PostgreSQL/Kafka architecture visible without requiring contract knowledge. Finding: suitable for initial portfolio screening; avoid starting with component diagrams.

### Senior System Analyst

The Integration Landscape clearly separates REST from Kafka and preserves actor, provider, cancellation, confirmation, and ownership terminology. Component comments link responsibilities to operations, events, BRs, and schemas. Finding: traceability and business ownership are clear; detailed behavior remains appropriately delegated to BPMN and sequence diagrams.

### Solution Architect

Service/data ownership, absence of shared persistence, allowed synchronous dependencies, choreography, provider isolation, trust boundaries, and undecided deployment choices are explicit. Finding: the set supports architecture review without manufacturing cloud or framework decisions; the Container diagram is necessarily dense but remains bounded to principal relationships.

Across all three perspectives, system purpose, service boundaries, ownership, sync/async distinction, and external dependencies are understandable. Terminology is consistent and component complexity follows documented responsibility depth.

## Files created

- `diagrams/c4/system-context.puml`
- `diagrams/c4/container.puml`
- `diagrams/c4/integration-landscape.puml`
- `diagrams/c4/deployment-overview.puml`
- `diagrams/c4/component-order-service.puml`
- `diagrams/c4/component-payment-service.puml`
- `diagrams/c4/component-warehouse-service.puml`
- `diagrams/c4/component-delivery-service.puml`
- `diagrams/c4/component-courier-service.puml`
- `diagrams/c4/component-assignment-service.puml`
- `diagrams/c4/component-notification-adapter-service.puml`
- `diagrams/c4/component-map-adapter-service.puml`
- `diagrams/c4/README.md`
- `diagrams/c4/C4_REPORT.md`

## Files modified

None. No existing artifact outside `diagrams/c4` was changed.

## Assumptions

- Native PlantUML shapes carry C4 abstraction meaning without relying on a remote include.
- The trusted Identity Provider is an external capability required by security; its product and approach remain unspecified.
- A schema may be physically co-located or isolated later without changing its exclusive logical owner.
- Direct REST ingress does not imply a selected edge topology; API entry design remains undecided.

## Warnings

1. C4-specific macro semantics were not separately validated; native PlantUML syntax and structural/semantic architecture checks were used.
2. Deployment remains logical. Physical topology, edge routing, identity-provider selection, secret platform, and infrastructure sizing require later decisions.

## Remaining risks

- Future contract or ownership changes can make diagrams stale unless trace validation runs in CI.
- Dense Container routing may vary across Graphviz versions even though semantics and labels remain stable.
- Identity-provider and edge decisions can materially alter trust-boundary details.
- Choreography operational complexity remains a known ADR-010 consequence and requires reconciliation/observability at implementation time.

## Contradictions

None found among the reviewed source-of-truth artifacts. Consequently, no affected element was stopped or omitted for source conflict.
