# External Integrations

## Purpose
Define behavior at external system boundaries.

## Scope
Payment Provider, Notification Service, and Map Provider authentication, timeout, retry, and failure handling.

## Assumptions
- Exact provider protocols and credentials are selected later.
- All calls use encrypted transport and secrets management.

## Common Policy
Use service credentials with least privilege, explicit connection and response timeouts, bounded retries with exponential backoff and jitter, circuit breaking, correlation propagation where supported, redacted structured logging, and metrics by operation/outcome. Retry only idempotent operations or operations protected by a provider idempotency key. Never retry authentication, validation, or definitive business rejection failures automatically.

Every integration has an accountable internal owner, provider operation inventory, data-classification record, quota/capacity budget, sandbox strategy, contract/version monitoring, credential rotation runbook, reconciliation procedure, and exit/degradation plan. Timeout values, retry count, concurrency limit, and circuit thresholds are configuration with safe bounds, not undocumented library defaults. Provider success is validated for expected identity, Order reference, amount/currency or location context before it changes owned state.

## Payment Provider
- **Authentication:** provider-supported machine identity; credentials rotated without code changes.
- **Timeouts:** strict connect and end-to-end deadlines within caller latency budgets.
- **Retries:** authorization retries require the stable business idempotency key. An ambiguous timeout triggers status reconciliation before another authorization attempt.
- **Failure handling:** definitive decline produces PaymentAuthorizationFailed; transient exhaustion leaves Payment recoverable and alerts operations; mismatched provider outcomes require reconciliation. Sensitive payment credentials and full instrument data must never enter the system.
- **Edge cases:** duplicate provider records, late success after local timeout, amount/currency mismatch, expired authorization, void failure, rate limiting, and provider clock skew require reconciliation and must not be guessed from HTTP status alone.

## Notification Service
- **Authentication:** service credential limited to approved channels/templates.
- **Timeouts and retries:** short timeout; asynchronous bounded retry because notification is not part of business-state transactions.
- **Failure handling:** delivery failure is recorded and dead-lettered after retry exhaustion; it does not roll back a completed business action. PII is minimized.
- **Edge cases:** provider acceptance is not proof of recipient delivery; duplicate requests use a stable notification identity; invalid contact/template is non-retryable; channel suppression and consent policy are honored.

## Map Provider
- **Authentication:** restricted API credential stored as a secret.
- **Timeouts and retries:** short timeout; retry transient errors within the requesting workflow budget; cache results according to provider terms.
- **Failure handling:** degraded assignment may use configured non-map criteria; actions requiring a validated Address fail clearly. Provider unavailability never fabricates distance or coordinates.
- **Edge cases:** ambiguous/geographically invalid Address, multiple geocoding candidates, stale cache, route outside Courier capability, quota exhaustion, and provider-coordinate changes are recorded with source/freshness. A route estimate is advisory and never proof of serviceability by itself.

## Provider Callbacks
Callbacks are not assumed in current flows. If a provider requires them, the owning adapter validates signature, timestamp, replay nonce/event identity, expected provider account, and payload association; acknowledges only after durable receipt; processes idempotently; and reconciles rather than trusting callback arrival order. Introducing a new callback-driven business transition requires an ADR and event catalog update.

## Related Documents
[security.md](security.md), [error-handling.md](error-handling.md), [non-functional-requirements.md](non-functional-requirements.md).
