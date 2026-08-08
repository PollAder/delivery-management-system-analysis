# Acceptance Criteria

## Design-baseline acceptance

| Area | Acceptance criterion | Evidence |
|---|---|---|
| Business semantics | Entities, actors, services, rules, statuses, and ownership are unambiguous and internally consistent | [OpenSpec review](../.openspec/REVIEW_REPORT.md) |
| REST contract | Every operation has versioned path, metadata, security, responses, and valid schemas/examples | [OpenAPI report](../api/openapi/OPENAPI_REPORT.md) |
| Event contract | Every event has one producer, documented consumers, valid schema/example, retry/DLQ guidance | [AsyncAPI report](../api/asyncapi/ASYNCAPI_REPORT.md) |
| Persistence | Every table has one schema owner; no cross-service FK; local integrity/outbox/inbox/idempotency are represented | [Schema report](../database/SCHEMA_REPORT.md) |
| Processes | Success, failure, cancellation, confirmation, reassignment, and reconciliation match rules/statuses | [BPMN report](../diagrams/bpmn/BPMN_REPORT.md) |
| Interactions | REST/event/table/rule references resolve and local transaction boundaries are preserved | [Sequence report](../diagrams/sequence/SEQUENCE_REPORT.md) |
| Examples | All 34 operations appear in Postman; request/event examples validate; limitations are explicit | [Examples report](../examples/EXAMPLES_REPORT.md) |
| Portfolio release | Links, privacy, terminology, ownership, status, and cross-artifact traceability pass | [Final QA report](../FINAL_QA_REPORT.md) |

## Implementation acceptance gates

An eventual implementation must additionally prove all allowed and representative forbidden transitions, BR-001 through BR-038, authorization boundaries, duplicate commands/events, concurrency races, provider ambiguity, recovery, SLOs, capacity, retention, restore, and disaster recovery under NFR-001 through NFR-030.

Live PostgreSQL migration execution, runtime API/Kafka tests, provider contract tests, and production security evidence are not claimed by this repository.

