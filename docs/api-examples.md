# API Examples

## Purpose

This guide is the portfolio-facing entry point for exploring the Delivery Management System REST and Kafka contracts. The examples are synthetic and contract-driven; this repository does not include a running application.

## Quick start

### HTTP client files

Open the files under [`examples/http/`](../examples/http/) with VS Code REST Client or a JetBrains HTTP Client. Set `@baseUrl` to an available implementation URL and replace `@accessToken` with a non-production token carrying the operation's documented OAuth scope. The supplied `http://localhost:8080` value is illustrative, not evidence of a deployed service.

The principal files are:

- [`order-flow.http`](../examples/http/order-flow.http) — create, retrieve, list, and cancel an Order.
- [`payment.http`](../examples/http/payment.http) — query and reconcile Payment state.
- [`courier.http`](../examples/http/courier.http) — Courier availability and Assignment acceptance.
- [`delivery.http`](../examples/http/delivery.http) — pickup, handoff, confirmation, filtering, and current-state retrieval.
- [`concurrency-and-idempotency.http`](../examples/http/concurrency-and-idempotency.http) — safe retry and stale version behavior.
- [`error-cases.http`](../examples/http/error-cases.http) — contract-defined error outcomes without fault injection.
- [`curl-examples.md`](../examples/http/curl-examples.md) — shell-compatible copies of the main commands.

### Postman

Import the [Postman collection](../examples/postman/delivery-management-system.postman_collection.json) and optional [local example environment](../examples/postman/local-example.postman_environment.json). The collection contains all 34 OpenAPI operations in eight service folders. Configure `baseUrl`, `accessToken`, identifiers, metadata IDs, `idempotencyKey`, and the current `etag` before sending a request. Never store production credentials in exported environments.

## Authentication disclaimer

OpenAPI defines human and workload OAuth schemes and least-privilege scopes, but the trusted Identity Provider product and runtime token endpoints are not selected. Placeholder tokens demonstrate header shape only. Every owning service must still enforce token validation, actor identity, scope, role, and resource ownership.

## Core behaviors

### Idempotency

Send `createOrder` twice with the same actor, Idempotency key, and identical body. The retry returns the original outcome and creates no additional business effect. Reusing the key with different content is a `409 Conflict`. Use a new Request ID for a transport retry and preserve the Correlation ID for the distributed flow.

### Optimistic concurrency

Read a resource and retain its ETag. State-changing operations that declare `If-Match` require that exact current version. A stale value returns `412 Precondition Failed` with no History, outbox, or business-state side effect; an omitted value returns `428 Precondition Required`.

### Error handling

Errors use the OpenAPI `Error` schema with `code`, `message`, `requestId`, `correlationId`, `occurredAt`, and `retryable`, plus field violations where applicable. The examples document `400`, `401`, `403`, `404`, `409`, `412`, `422`, `428`, `429`, and `500`; Map Adapter operations also define `502` and `504`. They do not prescribe a way to manufacture server errors.

## Contract limitations

Delivery creation and initial Courier Assignment are event-driven consequences of `OrderPrepared` and subsequent reservation choreography; no synchronous create operation exists. OpenAPI also defines no tracking-history endpoint. `getDelivery` exposes current Delivery state, while History remains service-local persistence. These examples do not invent substitutes.

## Recommended demo flow

1. Create an Order with [`order-flow.http`](../examples/http/order-flow.http), then show the idempotent retry.
2. Follow `OrderCreated` and `PaymentAuthorized` in the [event catalog](event-catalog.md).
3. Explain event-driven Delivery creation with the [assignment sequence](../diagrams/sequence/delivery-creation-and-courier-assignment.puml).
4. Accept the Assignment and demonstrate pickup, handoff, and confirmation with the Courier and Delivery HTTP files.
5. Show a stale `If-Match` request and the contract-defined `412` response.

## Five-minute portfolio path

1. Open the repository [README](../README.md).
2. Open the [C4 Container diagram](../diagrams/c4/container.puml).
3. Inspect the [OpenAPI contract](../api/openapi/openapi.yaml).
4. Walk through the successful [Order HTTP flow](../examples/http/order-flow.http).
5. Inspect corresponding events in [AsyncAPI](../api/asyncapi/asyncapi.yaml) and the [event catalog](event-catalog.md).
6. Open the [successful-flow sequence diagrams](../diagrams/sequence/README.md).
7. Finish with the [ERD index](../diagrams/erd/README.md).

## End-to-end scenarios

The eight traceable scenarios are indexed in [`examples/scenarios/`](../examples/scenarios/): successful fulfillment, Payment failure, cancellation, Assignment expiry, duplicate request, optimistic concurrency, duplicate Kafka event, and Payment reconciliation.

## Sources of truth

- [OpenSpec](../.openspec/README.md) — business semantics.
- [OpenAPI](../api/openapi/openapi.yaml) — HTTP contracts.
- [AsyncAPI](../api/asyncapi/asyncapi.yaml) — event contracts.
- [Sequence diagrams](../diagrams/sequence/README.md) — interaction ordering and recovery branches.
