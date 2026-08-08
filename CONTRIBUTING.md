# Contributing

## Source of Truth

Read [.openspec/README.md](.openspec/README.md) and every authority document relevant to a proposed change before editing. OpenSpec is normative. Derived documentation and future artifacts must not contradict it, rename canonical concepts, or introduce undocumented business logic.

If a contribution changes an assumption, Business Rule, status, entity, service boundary, event semantic, architecture decision, security requirement, or non-functional requirement, update its owning OpenSpec document first. Consequential architecture changes require an ADR in [.openspec/decisions.md](.openspec/decisions.md).

## Contribution Workflow

1. Identify the authoritative OpenSpec document and applicable identifiers.
2. Keep the change focused and use canonical terminology from [.openspec/glossary.md](.openspec/glossary.md).
3. Update affected references and traceability in the same change.
4. Validate Markdown links, naming, identifiers, and consistency.
5. Explain the change, affected rules/decisions, validation, risks, and follow-up work in the pull request.

## Documentation Rules

Follow [.openspec/documentation-conventions.md](.openspec/documentation-conventions.md) and [.openspec/coding-conventions.md](.openspec/coding-conventions.md). Do not duplicate authoritative definitions in `docs/`; link to OpenSpec and add audience-focused explanation only in the appropriate roadmap phase.

## Review Expectations

Reviewers verify OpenSpec alignment, terminology, ownership, status transitions, security/privacy impact, backward compatibility, and working links. A change with unresolved contradictions is not ready to merge.

## Conduct and Security

Participation is governed by [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Report vulnerabilities through [SECURITY.md](SECURITY.md), not a public issue.
