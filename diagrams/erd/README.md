# Entity-relationship diagrams

## Purpose

This ERD set provides conceptual, logical, and service-physical views of the Delivery Management System data model. OpenSpec defines business meaning and ownership; the PostgreSQL migrations define physical tables, columns, keys, and constraints. These diagrams are derived navigation aids and do not replace either authority.

## View levels

| View | Question answered | Included | Intentionally omitted |
|---|---|---|---|
| Conceptual | Which business concepts relate, and which service owns them? | Canonical entities, service-local History families, warehouse preparation state, business cardinalities, aggregate boundaries | SQL types, keys, indexes, cross-cutting tables, operational metadata |
| Logical | How are owned records organized across all service schemas? | All 18 business/operational tables, important keys, statuses, identifiers, lifecycle fields, local and logical relationships | Repetitive technical columns and the 24 cross-cutting tables |
| Physical service ERD | What does one service schema persist exactly? | Every table in that schema, important physical fields and keys, and exact same-schema foreign keys | Index inventory and unpersisted business process behavior |
| Inter-service reference map | Which stored identifiers cross an ownership boundary, and how are they synchronized? | Business aggregate references and technical Kafka event-identity flow | Correlation-only fields, provider identifiers, and relationships unsupported by a contract |

## Diagram inventory

| Diagram | Purpose |
|---|---|
| [Conceptual ERD](system-conceptual.puml) | Canonical business concepts, aggregate boundaries, ownership, and business cardinalities |
| [Logical ERD](system-logical.puml) | Business and operational tables across all eight service-owned schemas |
| [Order Service ERD](service-order-service.puml) | Complete `order_service` physical model |
| [Payment Service ERD](service-payment-service.puml) | Complete `payment_service` physical model |
| [Warehouse Service ERD](service-warehouse-service.puml) | Complete `warehouse_service` physical model |
| [Delivery Service ERD](service-delivery-service.puml) | Complete `delivery_service` physical model |
| [Courier Service ERD](service-courier-service.puml) | Complete `courier_service` physical model |
| [Assignment Service ERD](service-assignment-service.puml) | Complete `assignment_service` physical model |
| [Notification Adapter Service ERD](service-notification-adapter-service.puml) | Complete `notification_adapter_service` physical model |
| [Map Adapter Service ERD](service-map-adapter-service.puml) | Complete `map_adapter_service` physical model |
| [Inter-service reference map](inter-service-reference-map.puml) | Cross-boundary logical identifiers and synchronization mechanisms |

## Recommended reading order

1. Read the [OpenSpec entry point](../../.openspec/README.md), [domain model](../../.openspec/domain-model.md), and [architecture](../../.openspec/architecture.md).
2. Use the conceptual ERD to establish business vocabulary and ownership.
3. Use the logical ERD to understand schema boundaries and business-record structure.
4. Open the relevant service ERD for physical-table detail.
5. Use the inter-service reference map when reviewing integration, eventual consistency, or reconciliation.
6. Confirm exact DDL in the [initial schema](../../database/sql/001_initial_schema.sql), [constraints](../../database/sql/003_constraints.sql), and [outbox/inbox migration](../../database/sql/005_outbox_inbox.sql).

## Ownership and relationship conventions

Each PostgreSQL schema is exclusively owned by its canonical microservice. A solid relationship represents an actual SQL foreign key and appears only inside one service-owned schema. A dashed relationship represents a documented logical reference across service boundaries; it never implies a database foreign key, join, shared transaction, or permission to read another service's schema.

Cross-service references may be temporarily unresolved or stale because Kafka-based choreography is eventually consistent. The service owning the target aggregate remains authoritative. Synchronization uses the events and REST interactions defined by OpenSpec, OpenAPI, and AsyncAPI, with inbox deduplication, optimistic concurrency, and reconciliation protecting local invariants.

Outbox `aggregate_id` is polymorphic publication metadata, inbox `event_id` identifies a received Kafka event, and notification `source_event_id` identifies the triggering event. These columns are not database foreign keys. Correlation ID, Request ID, causation ID, provider references, and hashes are trace, external, or deduplication identities rather than domain relationships.

## PlantUML rendering

Use PlantUML 1.2024.8 or later with Graphviz available. Validate without rendering:

```text
java -jar plantuml.jar -checkonly diagrams/erd/*.puml
```

Render a selected source outside this repository stage when a rendered format is authorized:

```text
java -jar plantuml.jar diagrams/erd/system-conceptual.puml
```

Every source embeds the same visual conventions and has no external include dependency. This stage intentionally contains no generated PNG or SVG files.

## Traceability

- Entity meanings and relationships: [domain model](../../.openspec/domain-model.md).
- Service boundaries and interactions: [microservices](../../.openspec/microservices.md) and [architecture](../../.openspec/architecture.md).
- Status meaning: [status models](../../.openspec/status-models.md).
- Physical tables and columns: [initial schema](../../database/sql/001_initial_schema.sql) and [outbox/inbox migration](../../database/sql/005_outbox_inbox.sql).
- Foreign and unique keys: [constraints](../../database/sql/003_constraints.sql) and [indexes](../../database/sql/002_indexes.sql).
- REST identifiers: [OpenAPI contract](../../api/openapi/openapi.yaml).
- Event identifiers and synchronization: [AsyncAPI contract](../../api/asyncapi/asyncapi.yaml).
- Design rationale and validation baseline: [database design](../../docs/database-design.md) and [schema report](../../database/SCHEMA_REPORT.md).

Every SQL table appears in exactly one service ERD. The conceptual and logical diagrams intentionally repeat business concepts at different abstraction levels. Relationship labels identify the SQL foreign key or the documented logical synchronization mechanism.

## Known limitations

- Diagrams do not encode the directed status-transition graphs; use the authoritative status models.
- Conditional uniqueness and complex checks are summarized, not reproduced in full; inspect SQL before changing persistence behavior.
- Exact retention, anonymization, partitioning, and capacity decisions remain unresolved release gates and are not inferred visually.
- Dashed relationship cardinalities express current-scope business intent, not immediate distributed referential integrity.
- Technical event-identity arrows summarize the reusable outbox/inbox pattern rather than drawing every producer-consumer pair.
