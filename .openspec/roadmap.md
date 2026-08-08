# Roadmap

## Purpose
Sequence future repository work while preserving OpenSpec authority.

## Scope
Documentation and design stages; this is not a delivery schedule or commitment.

## Assumptions
- Each phase is reviewed before the next begins.
- Scope changes update OpenSpec first.

## Phases
1. **Phase 1 — OpenSpec:** establish and consistency-review this knowledge base; exit when all required documents, links, terminology, rules, statuses, and decisions are coherent.
2. **Phase 2 — Documentation:** create audience-focused explanations and operational narratives derived from OpenSpec; exit after traceability review.
3. **Phase 3 — OpenAPI:** define and validate REST contracts under ADR-005 and API guidelines; exit after contract and rule coverage review.
4. **Phase 4 — Database:** design service-owned logical/physical persistence artifacts under ADR-004; exit after ownership, transaction, retention, and indexing review.
5. **Phase 5 — Diagrams:** create architecture, sequence, state, and domain views under ADR-006; exit after comparison with authoritative text.
6. **Phase 6 — Examples:** add sanitized request, event, error, and business-scenario examples; exit when examples validate against their contracts.
7. **Phase 7 — Validation:** automate link, naming, schema, contract, and traceability checks; resolve all material discrepancies before declaring the design baseline complete.

Every phase must reference OpenSpec identifiers, must not silently rename canonical concepts, and must feed discovered contradictions back into the owning OpenSpec document.

## Related Documents
[project.md](project.md), [README.md](README.md), [decisions.md](decisions.md), [documentation-conventions.md](documentation-conventions.md).
