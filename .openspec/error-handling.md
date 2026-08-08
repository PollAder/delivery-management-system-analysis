# Error Handling

## Purpose
Define a unified, safe error classification and response model.

## Scope
REST errors, business errors, dependency failures, and retry decisions.

## Assumptions
- Internal exception details and sensitive data are never exposed to callers.
- Error codes are stable machine-readable identifiers.

## Unified Error Model
An error response contains: stable `code`, human-readable `message`, Request ID, Correlation ID, occurrence time, optional field violations, and optional retry guidance. It may include safe contextual details but never stack traces, secrets, provider credentials, or unnecessary PII.

## Classification
| Class | Retryable | Typical HTTP mapping | Examples |
|---|---|---|---|
| Authentication/authorization | No without changed credentials | `401`, `403` | Missing token, forbidden actor |
| Input validation | No without corrected input | `400`, `422` | Invalid quantity, missing Address field |
| Business conflict | Usually no without refreshed state | `409`, `422` | Forbidden transition, idempotency mismatch, ineligible cancellation |
| Not found | No | `404` | Unknown or concealed resource |
| Rate limit | Yes after indicated delay | `429` | Capacity protection |
| Transient dependency/system | Yes, bounded and idempotent | `502`, `503`, `504` | Provider timeout, temporary unavailability |
| Permanent internal defect | No automatic blind retry | `500` | Invariant violation |

Protocol errors additionally use `405` for unsupported methods with the allowed-method metadata, `406` for unacceptable representation, `412` for a failed supplied precondition, `415` for unsupported media type, and `428` when a required concurrency precondition is absent. The future API contract must choose one stable mapping where `409`, `412`, and `422` could overlap; clients must branch on `code`, not message text.

Business errors use domain-neutral stable codes mapped to the authoritative rule/status violation and are logged at an appropriate non-alarm level unless anomalous. Kafka consumers retry only transient technical failures; permanent messages go to dead-letter handling. Timeouts with ambiguous effects require reconciliation, not immediate duplicate action.

## Error Code Governance
- Codes use uppercase `SNAKE_CASE`, have one owning service and one stable semantic meaning, and are never reused after retirement.
- Field violations identify a safe JSON field path and allow-listed reason; multiple independent validation failures may be returned together.
- Dependency/provider details are translated into stable internal categories. Raw provider bodies and security-sensitive distinctions are retained only in protected diagnostics.
- The retryable flag is determined by failure semantics, idempotency protection, and current state, not solely by HTTP class. Responses may include `retryAfter` only when a safe retry is known.
- Partial success is forbidden for single-aggregate commands. Future bulk operations must define per-item atomicity and outcomes before introduction.

## Operational Handling
Every unexpected error records service, operation, aggregate reference where safe, Request ID, Correlation ID, code, classification, and causal chain in protected telemetry. Alerts aggregate repeated symptoms to prevent storms. Error handling itself is bounded: logging, tracing, notification, or audit dependency failure must not recursively exhaust resources. Required audit failure follows [security.md](security.md).

## Related Documents
[api-guidelines.md](api-guidelines.md), [messaging-guidelines.md](messaging-guidelines.md), [business-rules.md](business-rules.md).
