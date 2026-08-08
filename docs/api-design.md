# API Design

## Contract

The [OpenAPI 3.1 contract](../api/openapi/openapi.yaml) defines 34 versioned REST operations grouped by the eight canonical services. It documents contracts only; environment routing and an Identity Provider product are not selected.

## Design Conventions

- Plural resource paths under `/v1`; command outcomes use explicit subordinate resources such as cancellations, acceptances, pickups, and confirmations.
- OAuth security separates human and workload identities; owning services enforce scopes and resource authorization.
- Every operation accepts `X-Request-ID` and `X-Correlation-ID`.
- Retryable commands require `Idempotency-Key`; reuse with different content returns conflict.
- Competing state changes require `If-Match`; stale versions return `412` without side effects and missing preconditions return `428`.
- Collections use opaque cursor pagination, bounded page size, allow-listed filters, and deterministic sorting.
- Success codes distinguish creation (`201`), accepted asynchronous work (`202`), and completed synchronous operations (`200`).

## Error Model

Errors use a stable machine code, safe message, Request ID, Correlation ID, occurrence time, retryability, and optional field violations. Authentication, authorization, validation, conflict, concurrency, business-rule, rate-limit, internal, dependency-failure, and timeout outcomes use standard HTTP mappings.

## Deliberate Omissions

Delivery creation and initial Courier Assignment are event-driven. No REST tracking-History operation, Payment Provider callback, refund, or API Gateway is defined.

## Review Paths

[OpenAPI report](../api/openapi/OPENAPI_REPORT.md) · [API examples](api-examples.md) · [Postman collection](../examples/postman/delivery-management-system.postman_collection.json) · [REST guidelines](../.openspec/api-guidelines.md)

