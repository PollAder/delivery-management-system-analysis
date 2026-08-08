# C4 architecture diagrams

## Purpose

The C4 model explains the Delivery Management System through progressively more detailed architecture views: system context, containers, technology-neutral service components, integrations, and logical deployment. These diagrams exist to make system purpose, ownership, communication style, and external dependencies understandable without opening every contract.

OpenSpec remains the source of truth for architecture and business semantics. OpenAPI governs synchronous contracts, AsyncAPI and the event catalog govern asynchronous contracts, and the PostgreSQL design governs persistence ownership.

## Abstraction levels and inventory

| File | Level | Purpose | Primary audience | Source-of-truth artifacts |
|---|---|---|---|---|
| [system-context.puml](system-context.puml) | C4 Level 1 — System Context | Explain the system, human actors, and external systems in approximately one minute | Technical recruiter, analyst, architect, developer | OpenSpec project, glossary, stakeholders, architecture, integrations, security |
| [container.puml](container.puml) | C4 Level 2 — Container | Show all eight services, Kafka, owned PostgreSQL schemas, principal REST/event communication, and providers | Architect, senior analyst, developer | OpenSpec architecture/microservices, OpenAPI, AsyncAPI, database design |
| [integration-landscape.puml](integration-landscape.puml) | Supporting landscape | Summarize major synchronous and asynchronous integration families | Analyst, integration architect, developer | OpenAPI, AsyncAPI, event catalog, integrations |
| [deployment-overview.puml](deployment-overview.puml) | Logical deployment | Show trust boundaries, generic runtime/platform placement, encryption assumptions, and undecided topology | Solution architect, security reviewer, operations | OpenSpec architecture, security, NFRs, ADRs, database design |
| [component-order-service.puml](component-order-service.puml) | C4 Level 3 — Component | Decompose Order Service responsibilities | Developer, analyst | Order OpenAPI operations, Order/event rules, `order_service` schema, sequence diagrams |
| [component-payment-service.puml](component-payment-service.puml) | C4 Level 3 — Component | Decompose authorization, provider query reconciliation, and Payment lifecycle | Developer, analyst | Payment contracts, provider integration, `payment_service` schema |
| [component-warehouse-service.puml](component-warehouse-service.puml) | C4 Level 3 — Component | Decompose preparation processing and event safety | Developer, analyst | Warehouse contracts/rules, `warehouse_service` schema |
| [component-delivery-service.puml](component-delivery-service.puml) | C4 Level 3 — Component | Decompose Delivery lifecycle, confirmation, and synchronization | Developer, analyst | Delivery contracts/rules, `delivery_service` schema |
| [component-courier-service.puml](component-courier-service.puml) | C4 Level 3 — Component | Decompose Courier availability, reservation, and commitment | Developer, analyst | Courier contracts/rules, `courier_service` schema |
| [component-assignment-service.puml](component-assignment-service.puml) | C4 Level 3 — Component | Decompose candidate selection, reservation coordination, offers, responses, and recovery | Developer, analyst | Assignment contracts/rules, `assignment_service` schema |
| [component-notification-adapter-service.puml](component-notification-adapter-service.puml) | C4 Level 3 — Component | Explain the deliberately simple notification adapter | Developer, integration analyst | Notification contracts/integration, `notification_adapter_service` schema |
| [component-map-adapter-service.puml](component-map-adapter-service.puml) | C4 Level 3 — Component | Explain provider isolation, safe caching, and failure behavior | Developer, integration analyst | Map contracts/integration, `map_adapter_service` schema |

## Recommended reading order

1. Start with the System Context.
2. Read the Container view to understand service and data ownership.
3. Use the Integration Landscape to compare REST and Kafka dependencies.
4. Open only the component diagram for the service being analyzed.
5. Finish with the logical Deployment Overview for trust and platform boundaries.

## Notation

The sources use a validation-safe PlantUML rendering of C4 concepts without external include files:

- Actors represent documented human roles.
- Blue rectangles represent the system, services, logical components, or documented systems.
- Purple queues represent Kafka and canonical event-family communication.
- Green databases represent exclusively owned PostgreSQL schemas.
- Packages and nodes represent logical system, runtime, messaging, data, and trust boundaries.

Solid arrows represent synchronous REST relationships or documented external-provider requests. Dashed arrows represent asynchronous Kafka event-family relationships. Labels describe architectural purpose rather than listing every endpoint or event.

## Ownership conventions

Every canonical service has exactly one PostgreSQL schema:

| Service | Owned schema |
|---|---|
| Order Service | `order_service` |
| Payment Service | `payment_service` |
| Warehouse Service | `warehouse_service` |
| Delivery Service | `delivery_service` |
| Courier Service | `courier_service` |
| Assignment Service | `assignment_service` |
| Notification Adapter Service | `notification_adapter_service` |
| Map Adapter Service | `map_adapter_service` |

No shared business database exists. A service never reads or writes another service's schema. Cross-service identifiers and events are not database relationships.

External systems use neutral styling and canonical names: Upstream commerce channel, trusted Identity Provider, Payment Provider, Notification Service, and Map Provider. The Identity Provider product/approach is not selected. No API Gateway is defined, so none appears.

## Logical deployment disclaimer

The Deployment Overview is logical. It does not select cloud, region, availability zone, network ranges, load balancer, compute size, packaging, instance count, or service placement. Undecided items are explicitly labeled “Implementation decision not specified.”

## Traceability

PlantUML comments record relevant OpenSpec documents, operation IDs, events, schemas, BRs, and ADRs. Relationships trace to:

- [OpenSpec architecture](../../.openspec/architecture.md), [microservices](../../.openspec/microservices.md), [integrations](../../.openspec/integrations.md), and [ADRs](../../.openspec/decisions.md)
- [OpenAPI](../../api/openapi/openapi.yaml)
- [AsyncAPI](../../api/asyncapi/asyncapi.yaml) and [event catalog](../../docs/event-catalog.md)
- [database design](../../docs/database-design.md) and [schema report](../../database/SCHEMA_REPORT.md)

## Relationship to other diagram sets

- [BPMN](../bpmn/README.md) explains business responsibility, decisions, and outcomes.
- [Sequence diagrams](../sequence/README.md) explain interaction order, metadata, outbox/inbox behavior, and failure branches.
- [ERDs](../erd/README.md) explain canonical relationships, physical tables, keys, and service-owned persistence.
- OpenAPI and AsyncAPI remain contract sources rather than being reproduced in C4 labels.

## Rendering and validation

Validate all sources without rendering:

```text
java -jar plantuml.jar -checkonly diagrams/c4/*.puml
```

Render an individual source only when rendered artifacts are authorized:

```text
java -jar plantuml.jar diagrams/c4/system-context.puml
```

PlantUML 1.2024.8 or later is recommended. This stage intentionally contains no PNG or SVG files.
