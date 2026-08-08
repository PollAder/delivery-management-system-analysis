# Domain Model

## Purpose
Provide the single authoritative definition of every business entity.

## Scope
Entity purpose, conceptual attributes, relationships, ownership, and life cycle. This is not a database or API schema.

## Assumptions
- Identifiers are opaque and globally unique.
- Timestamps are UTC instants; status values are defined in [status-models.md](status-models.md).

## Customer
**Purpose:** identifies the person creating and receiving Orders. **Attributes:** Customer identifier, display name, verified contact channels, consent/privacy metadata, created/updated times. **Relationships:** owns Addresses and Orders. **Ownership:** Order Service. **Life cycle:** registered or referenced, updated, retained/anonymized under policy; never hard-deleted while required by active or audited Orders.

## Address
**Purpose:** represents a structured delivery destination. **Attributes:** Address identifier, Customer identifier, structured address components, delivery instructions, optional validated coordinates, validation state, created/updated times. **Relationships:** belongs to Customer; snapshotted by Order. **Ownership:** Order Service. **Life cycle:** created, validated/updated, selected, retired; changes never rewrite an existing Order snapshot.

## Order
**Purpose:** coordinates Customer delivery intent and fulfillment progress. **Attributes:** Order identifier, Customer identifier, Address snapshot, status, creation time, update time, version, idempotency identity. **Relationships:** contains OrderItems; has one Payment and one Delivery in current scope. **Ownership:** Order Service. **Life cycle:** follows Order Status to a terminal state.

## OrderItem
**Purpose:** immutable fulfillment snapshot of an item requested in an Order. **Attributes:** OrderItem identifier, Order identifier, external product reference, display description, quantity, handling metadata. **Relationships:** belongs to exactly one Order. **Ownership:** Order Service. **Life cycle:** created with Order and retained unchanged; corrections require Order cancellation/recreation in current scope.

## Payment
**Purpose:** records Payment Provider authorization for one Order. **Attributes:** Payment identifier, Order identifier, amount/currency supplied by upstream commerce context, status, provider reference, idempotency identity, failure reason category, authorized/updated times. **Relationships:** belongs to one Order. **Ownership:** Payment Service. **Life cycle:** pending, authorized/voided, failed, or cancelled according to Payment Status.

## Delivery
**Purpose:** controls movement and confirmation of one prepared Order. **Attributes:** Delivery identifier, Order identifier, Address snapshot reference, status, current Assignment reference, pickup/delivery/confirmation times, failure reason, version. **Relationships:** belongs to one Order; has sequential Assignments and History. **Ownership:** Delivery Service. **Life cycle:** created after readiness and follows Delivery Status to completion or cancellation.

## Courier
**Purpose:** represents a person eligible to perform Deliveries. **Attributes:** Courier identifier, identity reference, verified contact, capability/service-area metadata, status, current commitment reference, created/updated times. **Relationships:** receives Assignments. **Ownership:** Courier Service. **Life cycle:** enrolled, made available, reserved/busy, offline, or suspended.

## Assignment
**Purpose:** represents a time-bounded Delivery offer and resulting Courier commitment. **Attributes:** Assignment identifier, Delivery identifier, Courier identifier, status, offered/expiry/response/completion times, decline/failure reason, attempt number. **Relationships:** links exactly one Delivery and one Courier; a Delivery may have sequential Assignments. **Ownership:** Assignment Service. **Life cycle:** offered then accepted or closed according to Assignment Status.

## History
**Purpose:** immutable service-local evidence of business-state changes and privileged actions. **Attributes:** History identifier, aggregate type/identifier, event/action type, prior/new status when relevant, actor type/identifier, reason, occurred time, Request ID, Correlation ID, causation identity, and source service. **Relationships:** each History record belongs to exactly one subject aggregate; cross-service support views correlate records but do not merge their ownership. **Ownership:** the service that owns the subject aggregate owns its History records; there is no shared History database or central writer. **Life cycle:** appended in the same local transaction as the recorded state change where possible, never updated, retained under policy, and access-controlled; correction is represented by an additional record.

## Aggregate and Invariant Boundaries
- Order is the aggregate root for OrderItems and its immutable Address snapshot. Customer and reusable Address records have independent life cycles even though Order Service owns them.
- Payment, Delivery, Courier, and Assignment are separate aggregate roots owned by different services. Their identifiers are cross-service references, not transactional relationships.
- Exactly-one relationships in current scope are business invariants enforced through idempotency and unique ownership, not distributed database constraints.
- Warehouse preparation state is owned operational information of Warehouse Service and is intentionally not a separately named core business entity. Notification attempts and cached map results are adapter operational records, not core business entities.
- External product references, identity references, and provider references identify records outside the domain and do not transfer ownership into this system.

## Related Documents
[business-domain.md](business-domain.md), [status-models.md](status-models.md), [architecture.md](architecture.md).
