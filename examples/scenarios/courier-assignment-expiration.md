# Courier Assignment Expiration

## Purpose

Show server-time expiry winning over a late acceptance and enabling reassignment.

## Preconditions, actors, and initial state

Delivery is `ASSIGNED`; Courier is `RESERVED`; Assignment is `OFFERED` with an expiry time. Actors are Courier, Assignment Service, Courier Service, and Delivery Service.

## Flow

| Step | HTTP operations | Kafka events | State transitions | Persistence effects |
|---:|---|---|---|---|
| 1 | `getAssignment` | `CourierAssigned` already occurred | Assignment remains `OFFERED` until server expiry | offer and expiry evidence retained |
| 2 | A late `acceptAssignment` may be attempted | `AssignmentExpired` | Assignment `OFFERED -> EXPIRED`; Delivery `ASSIGNED -> ASSIGNING`; Courier `RESERVED -> AVAILABLE` | optimistic version winner, History/outbox/inbox |
| 3 | None—new assignment is event-driven | `CourierReservationRequested`, then reservation/assignment events | A new `OFFERED` Assignment can exist only after the prior one is terminal | new attempt number and separate Assignment |

## Expected outcome

Exactly one of acceptance or expiry wins. Late acceptance is rejected without side effects; no overlapping active Assignment exists.

## Failure or alternative branches

If acceptance commits first, the expiry action is stale. Reservation rejection cannot create an active Assignment.

## Traceability

| Type | References |
|---|---|
| Rules/statuses | BR-010–BR-013, BR-024, BR-025, BR-029; Assignment `OFFERED -> EXPIRED`; Delivery `ASSIGNED -> ASSIGNING`; Courier `RESERVED -> AVAILABLE` |
| Contracts | `getAssignment`, `acceptAssignment`; `CourierAssigned`, `AssignmentExpired`, `CourierReservationRequested` |
| Diagrams | [Assignment sequence](../../diagrams/sequence/delivery-creation-and-courier-assignment.puml), [BPMN index](../../diagrams/bpmn/README.md), [Assignment component](../../diagrams/c4/component-assignment-service.puml) |
| Persistence | `assignment_service.assignments`, `courier_service.couriers`, `courier_reservations`, `delivery_service.deliveries`, local History/outbox/inbox |

