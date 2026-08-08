# OpenAPI Contract Report

## Purpose

Record the scope, measured inventory, warnings, and validation results for the Delivery Management System OpenAPI 3.1 contract.

## Contract

- Contract: [openapi.yaml](openapi.yaml)
- OpenAPI version: `3.1.0`
- Serialization: YAML
- API major version: `/v1`
- Service tags: 8
- Path items: 31
- Operations: 34

## Endpoints Count

| Service | Operations |
|---|---:|
| Order Service | 9 |
| Payment Service | 3 |
| Warehouse Service | 5 |
| Delivery Service | 6 |
| Courier Service | 3 |
| Assignment Service | 4 |
| Notification Adapter Service | 2 |
| Map Adapter Service | 2 |
| **Total** | **34** |

The operation count includes read operations and explicit command-resource operations. Payment authorization, Delivery creation, and initial Assignment creation remain event-driven and therefore are not exposed as synchronous REST commands.

## Schemas Count

The contract defines **54 reusable schemas**. They cover:

- Canonical entities and owned operational records.
- Canonical Order, Payment, preparation, Delivery, Courier, and Assignment statuses.
- Command request bodies for allowed state changes.
- Cursor-paginated collection envelopes.
- Provider-isolated map results.
- The unified error model and field violations.

Each reusable schema has a description and applicable required fields, formats, constraints, or enums. Business status enums reproduce the authoritative values from OpenSpec without renaming them.

## Components Count

| Component category | Count |
|---|---:|
| Security schemes | 2 |
| Parameters | 27 |
| Headers | 5 |
| Schemas | 54 |
| Examples | 19 |
| Responses | 46 |
| **Total** | **153** |

Reusable components provide Request ID and Correlation ID propagation, idempotency keys, optimistic concurrency preconditions, cursor pagination, filtering, sorting, response headers, OAuth security, examples, success responses, and unified error responses.

## Warnings

- The server URL is deliberately relative (`/`) because OpenSpec defines independently deployable services but does not define environment hostnames, gateway topology, or deployment routing. Deployment-specific base URLs must be supplied without changing path semantics.
- OAuth endpoints use the reserved non-operational `example.invalid` domain because the trusted identity provider has not been selected. They must be replaced only after the identity-provider decision is approved, while preserving ADR-016.
- Human and workload scopes are contract-level least-privilege permissions. Concrete role-to-scope assignment remains subject to the OpenSpec stakeholder and security rules.
- Failure, cancellation, decline, and recovery reason values are bounded contract allow-lists. Any expansion that changes business meaning requires an OpenSpec-first Business Rule and glossary review.
- Notification-attempt states and cancellation-operation states are explicitly operational contract values, not canonical business statuses. They must never be used to rename or bypass the authoritative status models.
- Exact provider quotas, timeout values, retention periods, and production capacity limits remain unresolved OpenSpec review risks and are not invented by this contract.

## Validation Summary

| Validation | Result |
|---|---|
| OpenAPI 3.1 syntax and structure | Passed |
| Recommended OpenAPI lint rules | Passed with 0 errors |
| Broken local component references | 0 |
| External document references | 0 |
| Duplicate operation IDs | 0 |
| Duplicate component keys | 0 |
| Duplicate schemas | 0 |
| Duplicate reusable parameters | 0 |
| Unused components | 0 |
| Non-versioned paths | 0 |
| Non-plural root resources | 0 |
| Operations missing Request ID parameter | 0 |
| Operations missing Correlation ID parameter | 0 |
| Operations missing summary, description, operation ID, tags, responses, or security | 0 |
| Canonical service tags represented | 8 of 8 |

Validation used the Redocly OpenAPI 3.1 recommended rules plus repository-local checks for component use, unique names, operation metadata, versioning, plural root-resource naming, request metadata, and tag coverage.

## OpenSpec References

- [OpenSpec entry point](../../.openspec/README.md)
- [Domain model](../../.openspec/domain-model.md)
- [Business rules](../../.openspec/business-rules.md)
- [Architecture](../../.openspec/architecture.md)
- [REST API guidelines](../../.openspec/api-guidelines.md)
- [Status models](../../.openspec/status-models.md)
- [Kafka messaging guidelines](../../.openspec/messaging-guidelines.md)
- [Architecture decisions](../../.openspec/decisions.md)
- [Security](../../.openspec/security.md)
- [Error handling](../../.openspec/error-handling.md)
