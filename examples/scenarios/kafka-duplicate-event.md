# Kafka Duplicate Event

## Purpose

Demonstrate at-least-once delivery with one consumer-side business effect.

## Preconditions, actors, and initial state

`OrderPrepared` is durably published and Delivery Service has not processed its `eventId`. Actors are Warehouse Service, Kafka, Delivery Service, and Assignment Service.

## Flow

| Step | HTTP operations | Kafka events | State transitions | Persistence effects |
|---:|---|---|---|---|
| 1 | None | First `OrderPrepared` delivery | Delivery created once as `CREATED` | inbox, Delivery, History, and `DeliveryCreated` outbox atomically |
| 2 | None | Duplicate `OrderPrepared` with same `eventId` | No transition | existing inbox identity detects duplicate; no second Delivery/outbox effect |
| 3 | None | `DeliveryCreated` | Assignment Service begins assignment flow once | consumer inbox and owned assignment processing |

## Expected outcome

One Delivery per Order and no duplicate business effect; the duplicate transport delivery is observable but harmless.

## Failure or alternative branches

A payload hash conflict, stale event, sequence gap, or ownership conflict is recorded and reconciled. Exhausted technical processing uses the documented dead-letter topic; replay remains authorized and idempotent.

## Traceability

| Type | References |
|---|---|
| Rules/statuses | BR-016, BR-030, BR-031, BR-035; Delivery `CREATED` |
| Contracts | No HTTP operation; `OrderPrepared`, `DeliveryCreated` |
| Diagrams | [Kafka duplicate sequence](../../diagrams/sequence/kafka-duplicate-processing.puml), [BPMN index](../../diagrams/bpmn/README.md), [Delivery component](../../diagrams/c4/component-delivery-service.puml) |
| Persistence | `delivery_service.inbox_events`, `deliveries`, `delivery_history`, `outbox_events`; Assignment Service inbox |

