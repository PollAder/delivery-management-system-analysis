# Business Requirements

## Purpose

Summarize the business need and required outcomes of the Delivery Management System for stakeholders and portfolio reviewers. Detailed semantics remain authoritative in [OpenSpec](../.openspec/README.md).

## Business Context

The system coordinates delivery intent after an upstream commerce channel supplies an authenticated Customer, immutable fulfillment amount, and Order content. Independent Payment, warehouse, Courier, Assignment, and Delivery responsibilities must converge without shared databases or distributed transactions.

## Business Objectives

- Coordinate an Order from validated creation through Payment authorization, preparation, Courier Assignment, Delivery, confirmation, and completion.
- Prevent duplicate business effects, invalid state changes, and unsafe concurrent outcomes.
- Preserve clear responsibility, evidence, and traceability across distributed services and external providers.
- Recover predictably from Payment ambiguity, preparation failure, Assignment expiry, provider outage, duplicate events, and cancellation races.
- Protect Customer and Courier information through purpose-limited access and auditable controls.

## Stakeholders

| Stakeholder | Interest |
|---|---|
| Customer | Create and track an Order, cancel while eligible, and explicitly confirm receipt. |
| Courier | Manage availability, respond to an offered Assignment, and record pickup/handoff evidence. |
| Warehouse Employee | Prepare every OrderItem and record readiness or failure. |
| Support Operator | Investigate and perform explicitly authorized corrective actions with evidence. |
| Administrator | Govern access and configuration without implicit business override authority. |
| Business Owner and Operations Team | Own outcomes, policies, service health, and unresolved workflow handling. |

## Business Requirements

| Requirement | Required business outcome | Primary traceability |
|---|---|---|
| Valid Order intent | Accept only authenticated, valid, serviceable Order intent with an immutable Address, OrderItem, amount, and currency snapshot. | BR-019–BR-021; BP-001 |
| Safe Payment authorization | Authorize Payment exactly once and prevent preparation until authorization is definitive. | BR-001–BR-003, BR-022; BP-001/BP-005 |
| Complete preparation | Prepare all OrderItems with recorded checks before Delivery creation. | BR-014–BR-016; BP-001 |
| Exclusive Assignment | Reserve an eligible Courier and maintain at most one active Assignment per Delivery. | BR-010–BR-013, BR-024–BR-025; BP-003 |
| Controlled custody | Restrict pickup and handoff to the committed Courier and retain evidence. | BR-026–BR-027; BP-001 |
| Explicit confirmation | Require Customer or authorized Support Operator confirmation before completion; never auto-confirm. | BR-006–BR-007, BR-017, BR-028, BR-038; BP-006 |
| Safe cancellation | Accept cancellation only while eligible and converge Payment, preparation, Assignment, and Delivery work safely. | BR-004–BR-005, BR-023, BR-032, BR-037; BP-002 |
| Duplicate safety | Make equivalent retries and duplicate events produce one business effect. | BR-009, BR-030–BR-031; BP-004 |
| Concurrent command safety | Reject stale competing commands without side effects and preserve the winning outcome. | BR-024, BR-029, BR-032 |
| Immutable evidence | Record immutable History for state changes and privileged corrective actions. | BR-018, BR-034 |
| Provider isolation | Isolate Notification and Map Provider failures from authoritative business state. | BR-033–BR-035; BP-004 |

## Business Constraints

- Pricing, settlement, refund, inventory, route optimization, user interfaces, and physical infrastructure are outside current scope.
- There is no API Gateway, central orchestrator, shared business database, automatic Delivery confirmation, provider callback API, or terminal manual-review Payment status.
- Delivery creation and initial Courier Assignment are event-driven.
- Workload baselines, retention periods, provider capabilities, and accountable production teams remain pre-implementation gates.

## Success Criteria

Success means every accepted command or event produces an allowed, attributable, durable outcome; duplicate or stale work creates no duplicate effect; eligible workflows converge; and terminal completion occurs only after explicit confirmation. Quantitative quality targets are defined in the [NFR catalog](non-functional-requirements.md).

## Traceability

[Vision](../.openspec/vision.md) · [Stakeholders](../.openspec/stakeholders.md) · [Business processes](business-processes.md) · [Business Rules](business-rules.md) · [Acceptance criteria](acceptance-criteria.md)
