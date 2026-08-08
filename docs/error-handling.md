# Error Handling

## Principles

Errors must be deterministic, safe to expose, attributable, and clear about retryability. A rejected command changes no business state unless the contract explicitly accepts asynchronous work. Provider and notification failures cannot fabricate or reverse another service's owned fact.

## REST Outcomes

| HTTP status | Meaning in this repository |
|---:|---|
| `400` | Malformed request, invalid query, or field validation failure |
| `401` | Missing or invalid authentication |
| `403` | Authenticated actor lacks scope, role, or resource authority |
| `404` | Authorized lookup cannot find the resource without unsafe existence leakage |
| `409` | State/idempotency conflict not represented by an ETag failure |
| `412` | `If-Match` version is stale; no side effect |
| `415` | Unsupported request media type |
| `422` | Syntactically valid command violates a Business Rule or transition guard |
| `428` | Required concurrency precondition is absent |
| `429` | Rate limit exceeded; follow `Retry-After` |
| `500` | Internal failure; response remains sanitized |
| `502` / `504` | Adapter dependency failure or timeout where defined by OpenAPI |

The [OpenAPI Error schema](../api/openapi/openapi.yaml) carries `code`, `message`, `requestId`, `correlationId`, `occurredAt`, `retryable`, and optional violations.

## Kafka and Provider Failures

Transient consumer errors use bounded retry; poison/permanent failures move to a dead-letter topic with sanitized context. Replay is authorized and idempotent. Payment ambiguity remains `PENDING` until reconciliation; Notification failure stays operationally visible without business rollback; Map failure never fabricates coordinates or serviceability.

## Operational Evidence

Failures, declines, cancellation, suspension, and privileged recovery record an allow-listed reason category. Logs and traces must not contain secrets or unnecessary PII. See [OpenSpec error handling](../.openspec/error-handling.md) and [error examples](../examples/http/error-cases.http).

