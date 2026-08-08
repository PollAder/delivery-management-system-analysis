# Changelog

The format follows Keep a Changelog principles. This portfolio baseline uses semantic versioning for repository releases.

## [1.0.0] - 2026-08-08

### Added

- OpenSpec knowledge base with domain model, Business Rules, status models, NFRs, security requirements, and 19 ADRs.
- Reviewer-facing business, functional, non-functional, architecture, integration, data, messaging, security, and acceptance documentation.
- OpenAPI 3.1 contract covering 34 operations across eight services.
- AsyncAPI 3.0 contract, Kafka event catalog, and 32 validated event examples.
- PostgreSQL 16+ service-owned migrations, database design, and conceptual/logical/physical ERDs.
- Ten sequence diagrams, six BPMN 2.0 models, and twelve C4 architecture views.
- HTTP-client, cURL, Postman, and eight end-to-end scenario examples.
- Portfolio walkthrough, governance policies, architecture review, and final quality audit.

### Validated

- OpenSpec terminology, ownership, Business Rule, status, NFR, ADR, security, and integration consistency.
- OpenAPI/AsyncAPI syntax, references, examples, operation/event ownership, and cross-contract terminology.
- Static PostgreSQL structure, service-local foreign keys, constraints, indexes, History, idempotency, outbox, and inbox design.
- BPMN XML/reference/DI structure and existing `bpmn-moddle` evidence.
- Existing PlantUML parser evidence plus final static ERD, sequence, and C4 checks.
- Postman coverage of all 34 operations, JSON/schema examples, Markdown links, privacy, and publication hygiene.

### Known limitations

- No running application, live HTTP/Kafka behavior, or production security controls are supplied or claimed.
- SQL migrations were not executed against live PostgreSQL 16 because no usable runtime was available during final audit.
- PlantUML parsing could not be independently rerun in the final environment; prior PlantUML 1.2024.8 validation evidence is retained.
- Official BPMN XSD validation was not run; XML and `bpmn-moddle` validation evidence is documented.
- Workload baselines, retention periods, provider capability matrices, accountable production teams, and deployment/platform decisions remain pre-implementation gates.

## References

[Portfolio release](RELEASES.md) · [Final QA report](FINAL_QA_REPORT.md) · [OpenSpec](.openspec/README.md)

