# Examples Validation Report

## Executive Summary

The example set provides six executable HTTP-client files, portable cURL commands, a Postman Collection v2.1 representation of all 34 OpenAPI operations, a synthetic local environment, eight end-to-end scenario narratives, and a portfolio-facing usage guide. All examples are derived from the existing OpenAPI, AsyncAPI, OpenSpec, database, BPMN, sequence, ERD, and C4 artifacts.

Static validation found zero contract-mapping, request-body schema, JSON, traceability, or Markdown-link errors. No live HTTP or Kafka execution was performed because the repository contains no running application. Delivery creation, initial Courier Assignment, and tracking History are explicitly identified as non-REST or unavailable capabilities instead of being represented by invented endpoints.

## HTTP File Inventory

| File | Focus | Requests |
|---|---|---:|
| [`order-flow.http`](http/order-flow.http) | Order creation, retrieval, listing, cancellation, tracking limitation | 4 |
| [`payment.http`](http/payment.http) | Payment list, retrieval, reconciliation | 3 |
| [`courier.http`](http/courier.http) | Courier list/retrieval/availability and Assignment acceptance | 5 |
| [`delivery.http`](http/delivery.http) | Delivery list/retrieval, pickup, handoff, confirmation | 5 |
| [`concurrency-and-idempotency.http`](http/concurrency-and-idempotency.http) | Exact retry and stale ETag | 3 |
| [`error-cases.http`](http/error-cases.http) | `400`, `401`, `403`, `404`, `409`, `422`, `429`, and server-error documentation | 7 |
| [`curl-examples.md`](http/curl-examples.md) | Copy-paste principal operations | Documentation |
| **Total executable `.http` requests** |  | **27** |

Every executable request maps to an OpenAPI path and method. The fixed unknown UUID in the `404` example is an instance of `getOrder`; it intentionally does not use the collection's known `orderId` value.

## Postman Collection Metrics

| Metric | Result |
|---|---:|
| Collection schema | Postman Collection v2.1 |
| Service folders | 8 |
| Requests | 34 |
| Distinct path/method pairs | 34 |
| Lightweight `pm.test` assertions | 70 |
| Operations with JSON request bodies | 18 |
| Collection variables | 15 |
| Synthetic environment | 1 |

Tests check the primary success status and Correlation ID header for every request, store an ETag when returned, and verify a created-resource identifier for `201` operations. They are documentation-oriented checks, not a substitute for full acceptance, authorization, transition, or resilience testing.

## OpenAPI Coverage

- OpenAPI operations discovered: **34**.
- OpenAPI operations represented in Postman: **34**.
- Missing Postman operations: **0**.
- Extra or invented Postman operations: **0**.
- Duplicate Postman path/method pairs: **0**.
- Postman request bodies checked against their OpenAPI schemas: **18**.
- Request-body schema errors: **0**.
- HTTP examples with an unmapped operation: **0** after path-template matching.

The `.http` examples prioritize public portfolio scenarios; the Postman collection is the exhaustive operation inventory.

## Scenario Inventory

| Scenario | Primary concern |
|---|---|
| [`successful-order-to-delivery.md`](scenarios/successful-order-to-delivery.md) | Full successful choreography and explicit confirmation |
| [`payment-failure.md`](scenarios/payment-failure.md) | Definitive authorization rejection |
| [`order-cancellation.md`](scenarios/order-cancellation.md) | Eligibility and distributed compensation |
| [`courier-assignment-expiration.md`](scenarios/courier-assignment-expiration.md) | Server-time expiry, late acceptance, reassignment |
| [`duplicate-request.md`](scenarios/duplicate-request.md) | Command idempotency and key-content conflict |
| [`optimistic-concurrency-conflict.md`](scenarios/optimistic-concurrency-conflict.md) | Stale aggregate version rejection |
| [`kafka-duplicate-event.md`](scenarios/kafka-duplicate-event.md) | At-least-once delivery and inbox deduplication |
| [`payment-reconciliation.md`](scenarios/payment-reconciliation.md) | Ambiguous provider result resolution |

E2E scenarios: **8**.

## Scenario Traceability

Every scenario contains Purpose, Preconditions, Actors, Initial state, step-by-step flow, HTTP operations, Kafka events, state transitions, persistence effects, expected outcome, alternative branches, and traceability. References cover applicable sequence diagrams, the BPMN index, C4 service/container views, and owned PostgreSQL tables or aggregates. Static link validation found no broken scenario links.

## AsyncAPI Coverage

- Canonical AsyncAPI events referenced by scenarios: **24 distinct events**.
- Unknown event references: **0**.
- Referenced events are limited to scenario-relevant facts; the examples do not claim all 32 canonical events occur in the selected eight flows.
- Duplicate-event behavior uses `OrderPrepared` and `DeliveryCreated` and preserves at-least-once semantics without claiming exactly-once delivery.

## Business Rule Coverage

Scenarios reference **30 distinct Business Rules**: BR-001 through BR-005, BR-007, BR-009, BR-010, BR-012 through BR-014, BR-016 through BR-020, BR-022 through BR-025, BR-027, and BR-029 through BR-038 where applicable. No unknown Business Rule identifier was introduced. Rules not cited are outside the selected scenario emphasis; this set is illustrative documentation, not the NFR-024 verification suite.

## Status Coverage

All statuses used in executable data or scenario transitions match the canonical OpenSpec/OpenAPI enums. The scenarios cover the successful Order/Payment/preparation/Delivery/Courier/Assignment path plus `PAYMENT_FAILED`, cancellation, Assignment expiry, and concurrency-preserved current state. Operational notification-attempt values are not presented as canonical business statuses.

## JSON Validation

| Check | Result |
|---|---|
| Postman collection JSON parsing | Passed |
| Postman environment JSON parsing | Passed |
| JSON request bodies in Postman | Passed |
| OpenAPI JSON Schema validation of 18 Postman bodies | Passed, 0 errors |
| Synthetic UUID shapes | Passed by inspection and contract parsing |
| Synthetic date-time format | Environment export timestamp is valid ISO 8601; scenarios introduce no fabricated event payload timestamps |

## Postman Validation

The collection has the required v2.1 schema URI, `info`, foldered `item`, request, header, URL, body, event, and variable structures. All 34 request path/method pairs match OpenAPI. An official Postman runtime or live server was not used; runtime-specific behavior remains unverified.

## Markdown Validation

Relative links in the new Markdown files were resolved against the repository filesystem. Broken links: **0**. Required scenario sections and tables are present. Markdown formatting was statically inspected; no rendered-site generator was selected by the repository.

## Live Runtime Limitation

Live runtime validation: **not performed and not claimed**. `http://localhost:8080` is an illustrative placeholder only. Authentication, authorization, actual rate limiting, provider outcomes, Kafka delivery, persistence effects, and response examples require a conforming deployed implementation.

## Files Created

1. `examples/http/order-flow.http`
2. `examples/http/payment.http`
3. `examples/http/courier.http`
4. `examples/http/delivery.http`
5. `examples/http/error-cases.http`
6. `examples/http/concurrency-and-idempotency.http`
7. `examples/http/curl-examples.md`
8. `examples/postman/delivery-management-system.postman_collection.json`
9. `examples/postman/local-example.postman_environment.json`
10. `examples/scenarios/successful-order-to-delivery.md`
11. `examples/scenarios/payment-failure.md`
12. `examples/scenarios/order-cancellation.md`
13. `examples/scenarios/courier-assignment-expiration.md`
14. `examples/scenarios/duplicate-request.md`
15. `examples/scenarios/optimistic-concurrency-conflict.md`
16. `examples/scenarios/kafka-duplicate-event.md`
17. `examples/scenarios/payment-reconciliation.md`
18. `docs/api-examples.md`
19. `examples/EXAMPLES_REPORT.md`

## Files Modified

None. All files listed above were newly created; no pre-existing OpenSpec, OpenAPI, AsyncAPI, SQL, BPMN, ERD, sequence, or C4 artifact was changed.

## Warnings

1. OpenAPI exposes no tracking-History operation. Current Delivery state can be queried, but tracking history cannot be demonstrated over REST without a future OpenSpec-first contract decision.
2. Delivery creation and initial Courier Assignment are event-driven. Their scenarios link to canonical events and diagrams rather than inventing synchronous commands.
3. Postman validation is structural and schema-based. Runtime token acquisition, service routing, response semantics, and tests cannot be executed without an implementation.

Validation errors: **0**. Validation warnings: **3**.

## Remaining Risks

- A future contract revision can make copied examples stale unless OpenAPI/Postman and scenario traceability checks run in CI.
- The trusted Identity Provider, concrete base URLs, deployment routing, and scope-to-role assignments remain undecided.
- The examples cannot prove cross-service convergence, provider idempotency, Kafka replay safety, or database atomicity without implementation and integration tests.
- Contract-defined `429`, `500`, `502`, and `504` outcomes are documented without unsafe or undocumented fault-injection recipes.
