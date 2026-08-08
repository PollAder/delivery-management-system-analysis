# Security and Privacy

## Purpose
Define baseline identity, access, audit, PII, and sensitive-data requirements.

## Scope
Human and service access, data protection, privacy readiness, and security operations.

## Assumptions
- A trusted identity provider supports standards-based authentication.
- GDPR applicability depends on deployment jurisdiction; the design remains GDPR-ready.

## Requirements
- Human users authenticate through short-lived standards-based tokens; services use workload identity or rotated client credentials with mutual authentication where appropriate.
- Authorization combines role and resource ownership. Deny by default, enforce in every service, separate Administrator and Support Operator powers, and require stronger authorization for privileged recovery.
- Audit authentication events, permission/configuration changes, PII access where required, status transitions, and privileged actions. Audit evidence is append-only, time-synchronized, access-controlled, and correlated.
- Classify Customer names, contacts, Addresses, delivery instructions, and Courier identity/contact as PII. Collect the minimum, restrict by purpose, encrypt in transit and at rest, redact logs, and apply documented retention.
- Keep secrets in managed secret storage; never commit or emit them. Do not store full payment instrument data; use provider references/tokens.
- Support data inventory, lawful-basis/consent records where applicable, access/export, correction, erasure or irreversible anonymization subject to legal retention, retention enforcement, and processor records.
- Apply input validation, output encoding, dependency scanning, threat modeling, rate limiting, secure defaults, credential rotation, and incident response.

## Identity and Session Controls
- Validate token issuer, audience, signature, expiry, not-before time, algorithm allow-list, and required claims at every trust boundary. Do not trust actor or role fields supplied in business payloads.
- Administrator, Support Operator, Operations Team, and production Development Team access requires multi-factor authentication. Privileged sessions are short-lived, re-authenticated for high-impact actions, and protected from shared accounts.
- Workload identities are unique per service and environment. Service credentials cannot impersonate human actors; delegated human actions preserve both human and service identities.
- Revocation, role change, and employment termination propagate within NFR-012. Break-glass access is time-bound, approved, alerted, and reviewed after use.

## Authorization and Data Access
- Enforce deny-by-default authorization in the owning service for every command and query. Gateway checks are defense in depth, not the only enforcement.
- Customer ownership, offered/committed Courier identity, warehouse assignment, Support scope, and Administrator function are explicit resource checks. Prevent insecure direct object reference and existence leakage.
- Separate read, state-change, configuration, replay, reconciliation, and audit permissions. Bulk export and cross-Customer search require dedicated authorization and audit.
- Mask PII by actor purpose and workflow state. Courier access to Customer contact, Address, and delivery instructions starts only when operationally required and ends after Delivery retention policy permits.

## Cryptography, Secrets, and Network Security
- Use approved current protocol versions and cipher suites. Define certificate validation, rotation, and failure behavior; never downgrade encryption after failure.
- Encryption keys are environment-separated, access-controlled, rotated, and recoverable under tested procedures. Secret rotation must not require source changes or downtime.
- Segment public ingress, service traffic, data stores, Kafka, administrative interfaces, and provider egress. Default-deny egress limits server-side request forgery and credential exfiltration.
- Provider callbacks, if later introduced, require signature validation, replay protection, timestamp tolerance, source controls where useful, and idempotent reconciliation; callbacks are not trusted solely by network origin.

## Privacy and Retention Governance
- Before implementation, assign owner-approved retention periods to every entity field, History, event topic, log, trace, backup, cache, dead-letter record, and provider payload. “Indefinite” retention requires explicit legal justification.
- Privacy requests are identity-verified, authorized, auditable, and propagated to service-owned data, projections, and processors. Erasure must not destroy legally required audit evidence; use minimization or anonymization where justified.
- Non-production environments use synthetic or irreversibly anonymized personal data. Production PII cannot be copied for development convenience.
- Complete a data-flow inventory and threat/privacy assessment before external integration or production-like testing.

## Secure Engineering and Operations
- Pin and verify dependencies and build provenance; scan source, dependencies, containers, infrastructure, and secrets. Release artifacts are immutable and promoted between environments.
- Central security telemetry detects repeated authorization failures, privilege changes, credential misuse, suspicious exports, disabled controls, and audit gaps. Security alert access does not grant broad business-data access.
- Backups are encrypted and restoration authorization is separate from ordinary database access. Incident procedures cover credential compromise, PII breach, provider compromise, event poisoning, and audit-integrity failure.
- Audit records have integrity protection, restricted deletion, synchronized time, and an independently monitored write-failure path. A required audit failure blocks privileged mutation unless an approved fail-safe procedure applies.

## Related Documents
[stakeholders.md](stakeholders.md), [non-functional-requirements.md](non-functional-requirements.md), [database-guidelines.md](database-guidelines.md), [integrations.md](integrations.md).
