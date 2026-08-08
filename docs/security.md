# Security and Privacy

## Security Model

Security is enforced at every owning service, not delegated solely to an edge component. Human and workload identities are distinct; tokens are short-lived and validated for issuer, audience, signature, time claims, algorithm, scopes, roles, and resource ownership.

## Control Summary

| Area | Required controls |
|---|---|
| Authorization | Deny by default; Customer ownership, offered/committed Courier, warehouse assignment, Support scope, and Administrator function checks |
| Privileged access | MFA, short sessions, re-authentication, segregation of duties, break-glass approval/alert/review |
| Service identity | Unique workload identity per service/environment; no shared credentials or human impersonation |
| Data protection | Encrypted transport and sensitive storage; managed secret/key rotation; purpose-limited PII masking |
| Network | Segmented ingress, services, Kafka, databases, administration, and provider egress; default-deny egress |
| Audit | Immutable service-local History, integrity protection, synchronized time, monitored audit-write failure |
| Privacy | Data minimization, verified privacy requests, processor inventory, approved retention/anonymization, synthetic non-production data |
| Secure delivery | Dependency/provenance/secret scanning, threat modeling, immutable release artifacts, incident response |

## Privacy Gate

Exact retention and anonymization durations are intentionally unresolved. ADR-019 prohibits production-like personal or operational data until every storage class—including databases, Kafka, telemetry, dead letters, caches, backups, and provider payloads—has an approved policy.

## Provider Boundary

Provider credentials and payloads remain isolated in adapter/owning services. No callback API exists. Any future callback requires an OpenSpec-first decision, signature and timestamp validation, replay protection, source controls, and idempotent reconciliation.

## References

[Authoritative security specification](../.openspec/security.md) · [NFR catalog](non-functional-requirements.md) · [SECURITY policy](../SECURITY.md) · [C4 deployment view](../diagrams/c4/deployment-overview.puml)

