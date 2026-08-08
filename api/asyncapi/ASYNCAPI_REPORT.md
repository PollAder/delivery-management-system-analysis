# AsyncAPI Contract Report

## Executive Summary

The Delivery Management System asynchronous contract models all 32 canonical events declared by OpenSpec across eight producer-owned Kafka channels. Every message has one owning producer, explicit consumers, a reusable envelope, a minimized event-specific payload, Kafka key semantics, a correlation definition, headers, schema format declaration, and a synthetic example.

The contract uses at-least-once delivery semantics. It does not claim end-to-end exactly-once delivery. Consumer idempotency, aggregate-version checks, per-aggregate partition ordering, retry topics, dead-letter topics, poison-message handling, replay controls, compatibility, privacy, and topic authorization follow the OpenSpec messaging rules and ADRs.

No OpenSpec change was necessary. The canonical service catalog already supplied a complete event inventory, sole producer ownership, and explicit consumer relationships.

## Contract Inventory

| Measure | Count |
|---|---:|
| AsyncAPI version | `3.0.0` |
| Channels | 8 |
| Operations | 27 |
| Messages | 32 |
| Schemas | 75 |
| Distinct producers | 8 |
| Distinct consumers | 7 |
| JSON examples | 32 |

Map Adapter Service has no required Kafka consumption in the current service catalog, so seven of the eight services are consumers. Every service is the sole producer for its owned event family.

## Events by Owning Service

| Owning producer | Event count | Events |
|---|---:|---|
| Order Service | 4 | `OrderCreated`, `OrderCancellationRequested`, `OrderCancelled`, `OrderCompleted` |
| Payment Service | 5 | `PaymentAuthorizationPending`, `PaymentAuthorized`, `PaymentAuthorizationFailed`, `PaymentAuthorizationVoidPending`, `PaymentAuthorizationVoided` |
| Warehouse Service | 4 | `OrderPreparationStarted`, `OrderPrepared`, `WarehousePreparationFailed`, `WarehousePreparationCancelled` |
| Delivery Service | 7 | `DeliveryCreated`, `DeliveryPickedUp`, `DeliveryDelivered`, `DeliveryConfirmed`, `DeliveryCompleted`, `DeliveryFailed`, `DeliveryCancelled` |
| Courier Service | 3 | `CourierAvailabilityChanged`, `CourierReserved`, `CourierReservationRejected` |
| Assignment Service | 7 | `CourierReservationRequested`, `CourierAssigned`, `AssignmentAccepted`, `AssignmentDeclined`, `AssignmentExpired`, `AssignmentFailed`, `AssignmentCancelled` |
| Notification Adapter Service | 1 | `NotificationDeliveryFailed` |
| Map Adapter Service | 1 | `MapLookupFailed` |

## Topic Inventory

| Channel | Kafka topic | Owner | Partition key |
|---|---|---|---|
| `orderManagementEvents` | `dms.order-management.order-events.v1` | Order Service | `aggregateId` |
| `paymentManagementEvents` | `dms.payment-management.payment-events.v1` | Payment Service | `aggregateId` |
| `warehouseManagementEvents` | `dms.warehouse-management.warehouse-events.v1` | Warehouse Service | `aggregateId` |
| `deliveryManagementEvents` | `dms.delivery-management.delivery-events.v1` | Delivery Service | `aggregateId` |
| `courierManagementEvents` | `dms.courier-management.courier-events.v1` | Courier Service | `aggregateId` |
| `assignmentManagementEvents` | `dms.assignment-management.assignment-events.v1` | Assignment Service | `aggregateId` |
| `notificationIntegrationEvents` | `dms.notification-integration.notification-events.v1` | Notification Adapter Service | `aggregateId` |
| `mapIntegrationEvents` | `dms.map-integration.map-events.v1` | Map Adapter Service | `aggregateId` |

## Retry and Dead-Letter Topic Inventory

Retry and dead-letter topics carry operational retry/dead-letter records for their base event family; they do not create additional domain event names.

| Owner | Retry topic | Dead-letter topic |
|---|---|---|
| Order Service | `dms.order-management.order-events.retry.v1` | `dms.order-management.order-events.dead-letter.v1` |
| Payment Service | `dms.payment-management.payment-events.retry.v1` | `dms.payment-management.payment-events.dead-letter.v1` |
| Warehouse Service | `dms.warehouse-management.warehouse-events.retry.v1` | `dms.warehouse-management.warehouse-events.dead-letter.v1` |
| Delivery Service | `dms.delivery-management.delivery-events.retry.v1` | `dms.delivery-management.delivery-events.dead-letter.v1` |
| Courier Service | `dms.courier-management.courier-events.retry.v1` | `dms.courier-management.courier-events.dead-letter.v1` |
| Assignment Service | `dms.assignment-management.assignment-events.retry.v1` | `dms.assignment-management.assignment-events.dead-letter.v1` |
| Notification Adapter Service | `dms.notification-integration.notification-events.retry.v1` | `dms.notification-integration.notification-events.dead-letter.v1` |
| Map Adapter Service | `dms.map-integration.map-events.retry.v1` | `dms.map-integration.map-events.dead-letter.v1` |

## OpenAPI Consistency Results

- Identifier schemas use opaque UUID strings in both contracts.
- Event timestamps use the OpenAPI-compatible `date-time` format and represent UTC instants in examples.
- Money uses the same exact decimal-string amount and three-letter currency representation.
- Order, Payment, preparation, Delivery, Courier, and Assignment enums match OpenAPI exactly, with zero value or ordering mismatches.
- Canonical JSON field names use lower camel case in both contracts.
- Event payloads expose only producer-owned facts and cross-service references; no event treats another service's projection as authoritative.
- The event envelope keeps Correlation ID distinct from causation, trace, event, and aggregate identifiers.

## OpenSpec Traceability Results

- All 32 events listed in `.openspec/microservices.md` exist exactly once as AsyncAPI messages.
- Every message producer matches the owning service and owned aggregate or operational record.
- Every required consumer from the service catalog appears in a receive operation.
- Every message is traceable in [the event catalog](../../docs/event-catalog.md) to Business Rules, statuses, a business or integration outcome, and the AsyncAPI component.
- `OrderPrepared` remains the canonical warehouse-completion event. The non-canonical example name `WarehousePreparationCompleted` is intentionally excluded.
- Payment reconciliation reuses the existing definitive Payment events instead of inventing a second semantic event family.
- Duplicate processing creates no event because OpenSpec requires no duplicate business effect.
- Technical errors without a meaningful owned business or operational outcome remain telemetry or dead-letter diagnostics.

## Validation Results

| Check | Result |
|---|---|
| Official AsyncAPI parser | Passed with 0 errors |
| AsyncAPI version | Exactly `3.0.0` as requested |
| Parser advisories | 1: a newer AsyncAPI version exists; intentionally not adopted |
| Broken references | 0 |
| Duplicate message names | 0 |
| Duplicate schema names | 0 |
| Unused components | 0 |
| Event ownership errors | 0 |
| Broken operation-to-message references | 0 |
| Invalid topic names | 0 |
| Invalid event-name structure | 0 |
| OpenAPI status mismatches | 0 |
| Invalid JSON example files | 0 |
| Example-to-schema conformance failures | 0 |
| Duplicate example event IDs | 0 |
| Sensitive-data example flags | 0 |
| Broken Markdown links | 0 |

The official parser validates the AsyncAPI structure. JSON Schema 2020-12 validation checks every example against its referenced event-envelope schema. Repository checks additionally verify component use, ownership cardinality, topic and event naming, UUID/date-time constraints, status equivalence with OpenAPI, unique event IDs, and Markdown links.

## Files Created

- `api/asyncapi/asyncapi.yaml`
- `api/asyncapi/ASYNCAPI_REPORT.md`
- `docs/event-catalog.md`
- 32 files under `examples/events/`, one deterministic `*.v1.json` file per canonical event

## OpenSpec Files Modified

None. No omission or contradiction requiring an OpenSpec-first change was discovered.

## Assumptions

- Kafka bootstrap addresses are deployment-specific. `kafka.example.invalid:9093` is a reserved non-operational contract value.
- Kafka workload authentication is represented as X.509 mutual authentication; deployment may use another OpenSpec-compliant workload identity mechanism only after security review.
- Exact partition counts, replication, retention periods, retry delays, maximum attempts, and dead-letter retention remain governed deployment decisions and are not invented here.
- Retry and dead-letter topic names follow the base-topic convention and are operational companions rather than independent domain-event channels.
- Events with no required consumer remain available for authorized operational observation; their publication is not evidence of another business-state transition.

## Warnings

- The parser recommends AsyncAPI 3.1.0 because it is newer. The contract intentionally remains on 3.0.0 to satisfy the explicit task requirement.
- AsyncAPI 3.0 does not define `schemaFormat` as a standard Message Object field. Each message therefore declares the required value through the legal `x-schema-format` extension.
- `OrderCancellationRequested` and `CourierReservationRequested` are canonical OpenSpec names and are preserved even though their wording differs from a simple past-participle naming pattern.
- Four messages have no required Kafka consumer in the current service catalog: `PaymentAuthorizationPending`, `PaymentAuthorizationVoidPending`, `NotificationDeliveryFailed`, and `MapLookupFailed`. They remain owned, observable facts and are not assigned invented consumers.

## Remaining Risks

- Kafka serialization technology is still deferred by OpenSpec; the contract uses JSON Schema-compatible payload definitions without selecting Avro, Protobuf, or a registry implementation.
- Production retention and privacy periods remain unresolved until Business Owner and Compliance/Security Reviewer approval.
- Kafka authentication mechanism, broker topology, quotas, partition capacity, and disaster-recovery topology require platform decisions.
- Provider-specific failure classifications and retryability need contract tests against selected Payment Provider, Notification Service, and Map Provider behavior.
- Replay of events that can lead to external side effects requires implementation-time idempotency and reconciliation evidence.

## Related Documents

[AsyncAPI contract](asyncapi.yaml), [event catalog](../../docs/event-catalog.md), [OpenSpec entry point](../../.openspec/README.md), [microservices](../../.openspec/microservices.md), [messaging guidelines](../../.openspec/messaging-guidelines.md), [architecture decisions](../../.openspec/decisions.md), [OpenAPI contract](../openapi/openapi.yaml).
