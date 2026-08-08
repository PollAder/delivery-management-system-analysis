# Instructions for AI Assistants

## Purpose

Provide tool-neutral repository rules for AI coding and documentation assistants, including Codex, Claude Code, Cursor, Gemini CLI, and GitHub Copilot.

## Mandatory First Step

Before analyzing, generating, or changing repository content, read [.openspec/README.md](.openspec/README.md). Then read every OpenSpec authority document relevant to the task. Do not rely on a derived document when an OpenSpec authority exists.

## Source-of-Truth Rules

- Treat `.openspec/` as the single source of truth.
- Never contradict OpenSpec.
- Preserve canonical terminology from [.openspec/glossary.md](.openspec/glossary.md).
- Never rename an entity, service, actor, status, event, Business Rule identifier, non-functional requirement identifier, or ADR identifier without explicit authorization and an OpenSpec-first change.
- Preserve every accepted decision in [.openspec/decisions.md](.openspec/decisions.md).
- Preserve Business Rules in [.openspec/business-rules.md](.openspec/business-rules.md).
- Preserve statuses, transitions, guards, and synchronization rules in [.openspec/status-models.md](.openspec/status-models.md).
- Never invent undocumented business logic, failure behavior, permissions, ownership, transitions, integrations, or architecture.

## Change Discipline

If a requested change conflicts with OpenSpec or exposes an inconsistency, stop derived work and update the owning OpenSpec document first. Update affected cross-references and, for a consequential architecture change, add or supersede an ADR before continuing.

Derived documentation must reference OpenSpec and must not silently duplicate or redefine authoritative concepts. Keep changes within the requested scope. Do not create implementation artifacts in a roadmap phase that has not been authorized.

## Validation

After every change:

1. Validate all relative links.
2. Check canonical names and prohibited synonyms.
3. Check identifier uniqueness and references.
4. Check entity, service, event, and data ownership.
5. Check status names and allowed transitions.
6. Check affected Business Rules, NFRs, ADRs, security requirements, and assumptions.
7. Report unresolved ambiguity rather than inventing a decision.

## Relevant Authorities

- [OpenSpec entry point](.openspec/README.md)
- [Documentation conventions](.openspec/documentation-conventions.md)
- [Naming conventions](.openspec/coding-conventions.md)
- [Architecture review report](.openspec/REVIEW_REPORT.md)
