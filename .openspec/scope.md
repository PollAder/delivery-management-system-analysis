# Scope

## Purpose
Define the system boundary and prevent unapproved feature expansion.

## Scope
Functional and architectural coverage for the educational Delivery Management System.

## Assumptions
- An upstream commerce channel authenticates the Customer and transports Customer order intent; the Order is created and validated inside this system by Order Service.
- The upstream commerce channel supplies the authoritative fulfillment amount and currency because pricing is outside scope; Payment Service treats that snapshot as immutable.
- External providers expose usable authenticated interfaces.

## In Scope
- Customer, address, order-item snapshot, order, payment, warehouse preparation, delivery, courier, assignment, and history information required for delivery coordination.
- Payment authorization; warehouse preparation; delivery creation; courier assignment and acceptance; delivery execution; customer confirmation; cancellation.
- Actor-specific REST interactions and Kafka-based domain integration.
- Payment Provider, Notification Service, and Map Provider integration.
- Auditability, security, idempotency, operational monitoring, and failure recovery requirements.

## Out of Scope
- Product catalog, pricing, promotions, shopping cart, inventory optimization, procurement, payroll, courier compensation, taxation, accounting, and payment settlement/refunds.
- Returns, exchanges, partial delivery, split shipment, scheduled delivery slots, route optimization, and cash-on-delivery.
- User-interface implementation, production deployment, and provider procurement.
- API specifications, SQL, UML, PlantUML, implementation code, OpenAPI, and diagrams in the OpenSpec phase.

## Related Documents
[project.md](project.md), [vision.md](vision.md), [business-processes.md](business-processes.md).
