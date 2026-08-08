# Documentation Conventions

## Purpose
Define how normative repository documentation is written, linked, and maintained.

## Scope
Markdown structure, tables, identifiers, references, and cross-links.

## Assumptions
- Markdown renderers support CommonMark-compatible relative links and tables.
- English is mandatory.

## Formatting
- Use one level-one title, then sentence-case level-two headings; do not skip heading levels.
- Every OpenSpec document contains Purpose, Scope, Assumptions, and Related Documents sections.
- Prefer concise prose for rationale, numbered lists for ordered processes, bullets for unordered constraints, and tables only for genuinely tabular comparisons.
- Use backticks for statuses, fields, topic patterns, and literal technical values. Use canonical capitalization for entities and actors.

## Identifiers and Normative Language
Business processes use `BP-NNN`, business rules `BR-NNN`, non-functional requirements `NFR-NNN`, decisions `ADR-NNN`, and formal review findings `REV-NNN`. Identifiers are permanent and never reused; retired items remain marked superseded with a link. Use “must” for mandatory requirements, “should” for recommended practice, and “may” for permission.

## References and Cross-links
Use relative Markdown links with descriptive labels. Link to the owning document instead of duplicating a definition. A change author validates every link and searches for impacted canonical terms, statuses, identifiers, services, and entities. External sources include title, owner/publisher, stable URL, and access date when introduced.

## Change Discipline
Change a concept in its authority document, update dependents in the same change, add an ADR for consequential architectural decisions, and complete a contradiction and terminology review. Do not embed API specifications, SQL, UML, PlantUML, code, OpenAPI, or diagrams during Phase 1.

## Related Documents
[README.md](README.md), [glossary.md](glossary.md), [decisions.md](decisions.md).
