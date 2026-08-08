# REST API Guidelines

## Purpose
Define rules for future REST interfaces without specifying endpoints or schemas.

## Scope
Resource design, protocol semantics, compatibility, list operations, and request metadata.

## Assumptions
- Future APIs use HTTPS and JSON.
- OpenAPI artifacts are created only in roadmap Phase 3.

## Guidelines
- Use lowercase plural nouns and hyphenated URI path segments; do not put verbs in resource collection paths. Nest only where lifecycle ownership requires it.
- `GET` reads, `POST` creates or invokes a non-idempotent domain command protected by an idempotency key, `PUT` replaces when full replacement is supported, `PATCH` performs a defined partial update, and `DELETE` requests deletion only when domain policy permits.
- Use `200` for successful reads/updates, `201` for creation, `202` for accepted asynchronous work, `204` for successful no-body responses, `400` malformed input, `401` unauthenticated, `403` unauthorized, `404` absent/not-disclosable resource, `409` state or idempotency conflict, `422` business validation, `429` throttling, and `5xx` server/dependency failure.
- Prefer cursor pagination for high-volume mutable collections. Return stable sort order and a continuation token. Put bounded page size under server control.
- Use allow-listed filters and sort fields; document default ordering. Never expose arbitrary database query syntax.
- Major version is carried consistently in the URI. Additive compatible changes do not create a major version; breaking changes do.
- Mutating client commands require an `Idempotency-Key` where duplicate effects are possible. Retention and conflict semantics follow BR-009.
- Accept/generate `X-Request-ID` for a single request and `X-Correlation-ID` for the business flow; return both and propagate them.
- Use optimistic concurrency for competing updates and the unified error model.

## Representation and Protocol Rules
- Send and accept the explicit JSON media type and UTF-8 encoding. Reject unsupported media types with `415` and unacceptable response representations with `406`.
- JSON fields follow [coding-conventions.md](coding-conventions.md). Identifiers are opaque strings; clients must not derive meaning from them. UTC instants use RFC 3339 with an explicit offset; calendar dates are distinct values.
- Absent and explicit `null` have different meanings and must be documented. Unknown request fields are rejected for commands where silent acceptance could hide client errors; response consumers must tolerate documented additive fields.
- Responses must not expose persistence models, secrets, stack traces, or provider-specific details. PII fields require authorization and data minimization.
- Large binary content is outside current scope and must not be embedded in JSON without a later decision.

## Resource and Command Semantics
- Model stable business nouns as resources. A domain action that cannot be represented as ordinary state replacement may use a subordinate command resource named with a canonical noun; its preconditions, idempotency, and resulting asynchronous resource must be documented.
- `GET`, `HEAD`, `PUT`, and `DELETE` retain HTTP idempotency semantics. `POST` commands that can duplicate business effects require `Idempotency-Key`. `PATCH` must declare one patch format and must not infer omitted values as deletion.
- Successful creation returns the resource identifier and location. `202` returns a durable operation or business-resource reference that can be queried; it must not mean that the business action already succeeded.
- `DELETE` does not bypass retention, cancellation, or privacy rules. Business cancellation is a state-changing command, not generic record deletion.

## Pagination, Querying, and Caching
- Cursor tokens are opaque, tamper-resistant, scoped to the original filter/sort, and expire under documented policy. Page responses include items, effective page size, and next cursor when present; total count is optional and never required for high-volume paths.
- Sorting is deterministic and includes a unique tie-breaker. Invalid or unsupported filter/sort fields return a validation error rather than being ignored.
- Define maximum page size, filter complexity, URI length, and request body size. Reject excessive requests predictably.
- Authenticated or PII responses are non-cacheable by shared caches unless a specific security review permits them. Where caching is allowed, define validators and freshness; state-changing responses prevent stale intermediary reuse.

## Concurrency, Idempotency, and Time
- Represent aggregate version through an `ETag` or documented version field and require `If-Match` or the equivalent on race-sensitive commands. Missing required preconditions return `428`; stale preconditions return `412` or the consistently selected conflict mapping.
- Idempotency scope includes authenticated actor/client, operation, and key. Store a canonical request fingerprint, status, response reference, and retention expiry. An in-progress duplicate returns the same operation reference; a different fingerprint returns `409`.
- Servers use authoritative server time for expiry and transitions. Client timestamps may be recorded as evidence but do not determine ordering or eligibility.

## Security, Limits, and Compatibility
- Every operation declares authentication, authorization, resource-ownership checks, scopes/roles, rate-limit class, PII classification, and audit behavior. Collection authorization must be enforced before filtering to prevent existence disclosure.
- Return rate-limit and retry metadata without promising capacity. `Retry-After` is used for `429` and suitable temporary unavailability.
- Define endpoint-specific deadlines and cancel downstream work when callers disconnect where safe. A client timeout is not evidence that a command failed.
- Version negotiation, deprecation notice, compatibility window, and end-of-support date must be published before removing a major version. Security fixes may tighten validation without waiting for a major version when documented.
- Health, metrics, and administrative interfaces are separate from public business APIs and have stricter network and authorization controls.

## Related Documents
[error-handling.md](error-handling.md), [security.md](security.md), [coding-conventions.md](coding-conventions.md), [decisions.md](decisions.md).
