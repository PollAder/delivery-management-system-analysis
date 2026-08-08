# OpenSpec Knowledge Base

## Purpose
This directory is the single source of truth for the Delivery Management System. Every future requirement, API contract, schema, diagram, example, test, and implementation must conform to it.

## Scope
This index covers navigation, authority, and contribution order for the OpenSpec documentation.

## Assumptions
- Readers include analysts, architects, developers, testers, reviewers, and AI agents.
- When documents conflict, the concept-owning document listed below is authoritative; unresolved conflicts require an ADR.

## Reading Order
1. [project.md](project.md), [vision.md](vision.md), and [scope.md](scope.md).
2. [glossary.md](glossary.md) for canonical terminology.
3. [business-domain.md](business-domain.md), [domain-model.md](domain-model.md), and [business-processes.md](business-processes.md).
4. [business-rules.md](business-rules.md) and [status-models.md](status-models.md).
5. [architecture.md](architecture.md), [microservices.md](microservices.md), and [integrations.md](integrations.md).
6. The remaining engineering guidelines and [roadmap.md](roadmap.md).

## Authority Map
| Subject | Authoritative document |
|---|---|
| Business rules | [business-rules.md](business-rules.md) |
| Architecture | [architecture.md](architecture.md) |
| Vocabulary | [glossary.md](glossary.md) |
| Entity definitions | [domain-model.md](domain-model.md) |
| Statuses and transitions | [status-models.md](status-models.md) |
| Future REST rules | [api-guidelines.md](api-guidelines.md) |
| Kafka rules | [messaging-guidelines.md](messaging-guidelines.md) |
| Security and NFRs | [security.md](security.md), [non-functional-requirements.md](non-functional-requirements.md) |
| Architecture review findings | [REVIEW_REPORT.md](REVIEW_REPORT.md) |

## Usage Rules
- Read the authority document before creating an artifact.
- Use canonical names exactly; do not introduce aliases, entities, services, or statuses implicitly.
- Reference requirement, rule, and ADR identifiers in derived artifacts.
- Change the owning document first, update all affected cross-links, record consequential architectural changes in [decisions.md](decisions.md), and review the entire set for consistency.
- This OpenSpec describes future contracts but intentionally contains no API specification, SQL, UML, PlantUML, implementation code, or diagrams.

## Related Documents
All files in this directory are related; [documentation-conventions.md](documentation-conventions.md) defines maintenance rules.
