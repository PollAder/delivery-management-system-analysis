# ERD validation report

## Executive summary

The ERD set contains 11 PlantUML source diagrams: one conceptual model, one system logical model, eight service-physical ERDs, and one inter-service reference map. All 42 SQL tables appear exactly once across the physical service ERDs, with no extra diagram table. All 10 SQL foreign keys are represented as solid intra-service relationships, and every business cross-service identifier is represented with a dashed relationship and an explicit no-foreign-key meaning.

PlantUML 1.2024.8 parsed all 11 files successfully. Ownership, canonical terminology, status fields, physical names, REST identifiers, Kafka payload identifiers, and cardinalities were checked against OpenSpec, OpenAPI, AsyncAPI, and the SQL migrations. No contradiction requiring an OpenSpec or SQL change was found.

## Diagram inventory

| File | View | Entities or tables shown | Relationship declarations |
|---|---|---:|---:|
| `system-conceptual.puml` | Conceptual | 15 conceptual elements | 14 |
| `system-logical.puml` | Logical | 18 business/operational tables | 18 |
| `service-order-service.puml` | Physical | 8 tables | 4 |
| `service-payment-service.puml` | Physical | 5 tables | 1 |
| `service-warehouse-service.puml` | Physical | 5 tables | 1 |
| `service-delivery-service.puml` | Physical | 5 tables | 1 |
| `service-courier-service.puml` | Physical | 6 tables | 2 |
| `service-assignment-service.puml` | Physical | 5 tables | 1 |
| `service-notification-adapter-service.puml` | Physical | 4 tables | 0 |
| `service-map-adapter-service.puml` | Physical | 4 tables | 0 |
| `inter-service-reference-map.puml` | Cross-service reference | 15 reference nodes | 10 |

The conceptual count is 15 because the canonical History entity family is shown as six service-owned History elements and OpenSpec-required warehouse preparation state is shown explicitly. The canonical entity vocabulary contains nine entities: Customer, Address, Order, OrderItem, Payment, Delivery, Courier, Assignment, and History.

## Counts

| Measure | Count | Definition |
|---|---:|---|
| PlantUML diagrams | 11 | All `.puml` files in `diagrams/erd` |
| Service ERDs | 8 | One per canonical microservice/schema |
| Conceptual elements | 15 | Eight named core entity elements, six History-family elements, and warehouse preparation state |
| Canonical entities | 9 | OpenSpec domain-model entities, counting History once |
| Logical tables | 18 | Business and operational tables shown in the system logical ERD |
| Physical tables | 42 | All SQL tables shown once across service ERDs |
| Technical tables | 24 | Eight each of idempotency, outbox, and inbox tables |
| SQL intra-service relationships | 10 | Exact foreign keys from `003_constraints.sql` |
| Logical business cross-service references | 8 | Stored aggregate identifiers without database foreign keys |
| Technical event-identity references | 2 | Notification source event and reusable inbox-to-outbox event identity flow |
| Cross-service reference-map arrows | 10 | Eight business plus two technical references |
| Total relationship declarations | 52 | 14 conceptual + 18 logical + 10 physical + 10 reference-map declarations |
| Unresolved validation warnings | 0 | Known design risks are recorded separately |

## SQL table coverage

Automated comparison extracted 42 qualified `CREATE TABLE` names from the five SQL files and 42 schema-qualified entity mappings from the eight service ERDs.

| Check | Result |
|---|---|
| Missing SQL tables | Pass: 0 |
| Extra physical-diagram tables | Pass: 0 |
| Tables represented more than once across service ERDs | Pass: 0 |
| Duplicate entity aliases within a file | Pass: 0 |
| File-to-schema mapping | Pass: all 8 |

## Canonical entity coverage

| Canonical entity | Conceptual ERD | Logical ERD | Physical service ERD | Result |
|---|---|---|---|---|
| Customer | Customer | `customers` | Order Service | Pass |
| Address | Address | `addresses` | Order Service | Pass |
| Order | Order | `orders` | Order Service | Pass |
| OrderItem | OrderItem | `order_items` | Order Service | Pass |
| Payment | Payment | `payments` | Payment Service | Pass |
| Delivery | Delivery | `deliveries` | Delivery Service | Pass |
| Courier | Courier | `couriers` | Courier Service | Pass |
| Assignment | Assignment | `assignments` | Assignment Service | Pass |
| History | Six owned History families | Six History tables | Owning service ERDs | Pass |

Warehouse preparation state, courier reservation, notification attempt, and map lookup operational records are also represented at the levels where OpenSpec and SQL require them. No operational table is presented as a newly invented canonical entity.

## Ownership validation

| Schema | Required owner | Tables mapped | Result |
|---|---|---:|---|
| `order_service` | Order Service | 8 | Pass |
| `payment_service` | Payment Service | 5 | Pass |
| `warehouse_service` | Warehouse Service | 5 | Pass |
| `delivery_service` | Delivery Service | 5 | Pass |
| `courier_service` | Courier Service | 6 | Pass |
| `assignment_service` | Assignment Service | 5 | Pass |
| `notification_adapter_service` | Notification Adapter Service | 4 | Pass |
| `map_adapter_service` | Map Adapter Service | 4 | Pass |

No diagram places a table outside its SQL schema or implies shared table ownership.

## Foreign-key and cardinality validation

All 10 SQL foreign-key constraint names appear on one physical relationship: four in Order Service, one each in Payment, Warehouse, Delivery, and Assignment services, and two in Courier Service. No solid relationship crosses a service package. Local cardinalities reflect required child foreign keys and zero-or-many child records; Order-to-OrderItem is one-or-more because Order creation requires at least one OrderItem under the current business rules.

Cross-service cardinalities reflect the current-scope domain invariants while remaining dashed. In particular, an Order has one Payment and one Delivery in current scope; a Delivery may have sequential Assignments; each Assignment identifies one Delivery and one Courier. These are not distributed database constraints.

## OpenAPI traceability

OpenAPI exposes `orderId`, `deliveryId`, `courierId`, `assignmentId`, and `currentAssignmentId` on the corresponding resources and commands. Those identifiers map to the same physical IDs or logical-reference columns shown in the logical and service ERDs. Payment and preparation contracts carry `orderId`; Delivery carries `orderId` and optional `currentAssignmentId`; Assignment carries `deliveryId` and `courierId`. Canonical status and version fields are present without renaming.

The diagrams do not infer database relationships from URL parameters alone. Each shown relationship is additionally supported by OpenSpec domain ownership, SQL, or documented service interaction.

## AsyncAPI traceability

AsyncAPI payloads carry the same aggregate identifiers used by the stored logical references: Payment and preparation facts carry `orderId`; Delivery facts carry `deliveryId`, `orderId`, and, where applicable, `assignmentId`; reservation and Assignment facts carry `deliveryId`, `courierId`, and `reservationRequestId`. Event envelopes carry `eventId`, aggregate identity, Correlation ID, causation identity, and version metadata.

The reference map traces aggregate synchronization to the canonical Kafka event families rather than inventing point-to-point database relations. Notification `source_event_id` and inbox `event_id` are shown as Kafka event identities. Outbox `aggregate_id` remains polymorphic publication metadata and is intentionally not drawn as a foreign key.

## PlantUML validation

PlantUML 1.2024.8 with Graphviz 2.44.1 parsed every source through `-syntax` successfully. Validation produced 11 recognized diagram descriptions and zero syntax errors. No PNG or SVG was rendered. Every source contains its own style block and has no include dependency.

## Link and naming validation

| Check | Result |
|---|---|
| Broken relative Markdown links | Pass: 0 |
| Service ERD filename consistency | Pass: 8 of 8 use `service-<canonical-service-name>.puml` in kebab case |
| Duplicate relationship declarations within a diagram | Pass: 0 |
| Canonical service and entity names | Pass |
| SQL schema, table, and column names | Pass |

## Files created

- `diagrams/erd/system-conceptual.puml`
- `diagrams/erd/system-logical.puml`
- `diagrams/erd/service-order-service.puml`
- `diagrams/erd/service-payment-service.puml`
- `diagrams/erd/service-warehouse-service.puml`
- `diagrams/erd/service-delivery-service.puml`
- `diagrams/erd/service-courier-service.puml`
- `diagrams/erd/service-assignment-service.puml`
- `diagrams/erd/service-notification-adapter-service.puml`
- `diagrams/erd/service-map-adapter-service.puml`
- `diagrams/erd/inter-service-reference-map.puml`
- `diagrams/erd/README.md`
- `database/erd/ERD_REPORT.md`

## Files modified

None. No OpenSpec, SQL, OpenAPI, AsyncAPI, or other existing artifact required modification.

## Warnings

- The logical ERD intentionally omits the 24 repeated technical tables to remain readable; every one is present in its physical service ERD.
- Logical-reference cardinalities are current-scope business invariants, not guarantees of immediate cross-service referential integrity.
- The diagrams summarize unique and conditional unique keys but do not reproduce every check constraint or index.

## Remaining risks

- Future schema migrations can make diagrams stale unless table and foreign-key coverage checks run in the same delivery pipeline.
- Changes to event ownership or payload identifiers can invalidate synchronization labels even when SQL remains unchanged.
- Exact retention, anonymization, partitioning, and capacity policies remain unresolved outside this diagram stage.
- PlantUML layout may vary across renderer and Graphviz versions; semantic aliases and relationship labels, not visual position, are authoritative for review.

## Recommended controls

1. Run PlantUML `-checkonly` and SQL-to-service-ERD coverage checks for every persistence change.
2. Review OpenSpec, OpenAPI, AsyncAPI, SQL, and affected ERDs in one change whenever an identifier or relationship evolves.
3. Keep cross-service lines dashed and require an ADR/OpenSpec-first review before introducing any new synchronous dependency or ownership relationship.
