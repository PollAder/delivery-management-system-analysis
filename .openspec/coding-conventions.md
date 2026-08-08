# Naming and Coding Conventions

## Purpose
Define names for documentation and future technical artifacts.

## Scope
Files, directories, REST resources, Kafka topics/events, statuses, JSON, and database names.

## Assumptions
- The repository is documentation-first.
- Canonical business terms come from [glossary.md](glossary.md).

## Conventions
| Artifact | Convention | Example pattern |
|---|---|---|
| Files/directories | Lowercase kebab-case; Markdown uses `.md` | `business-rules.md` |
| REST resources | Lowercase plural nouns; hyphenated segments | `/delivery-assignments` |
| Kafka topics | `dms.<context>.<family>.v<major>`, lowercase kebab-case | `dms.order-management.order-events.v1` |
| Events | PascalCase, past tense | `DeliveryCompleted` |
| Statuses | Uppercase `SNAKE_CASE` | `READY_FOR_DELIVERY` |
| JSON fields | lower `camelCase` | `correlationId` |
| Database tables | plural lowercase `snake_case` | `order_items` |
| Database columns | lowercase `snake_case` with semantic suffixes | `created_at`, `order_id` |
| Identifiers in prose | Registered prefix plus three digits | `BR-001`, `NFR-001`, `ADR-001` |

Do not abbreviate canonical entity or service names unless the abbreviation is defined in the glossary. Service names use canonical context noun plus `Service`. Names must describe business meaning, not current implementation technology.

## Related Documents
[glossary.md](glossary.md), [documentation-conventions.md](documentation-conventions.md), [api-guidelines.md](api-guidelines.md), [messaging-guidelines.md](messaging-guidelines.md).
