# Business Domain

## Purpose
Describe the domain landscape, core processes, and business capabilities without duplicating entity definitions.

## Scope
Delivery coordination from order creation through customer-confirmed completion.

## Assumptions
- Entity definitions are owned exclusively by [domain-model.md](domain-model.md).
- Status vocabulary is owned exclusively by [status-models.md](status-models.md).

## Core Entities
The domain uses Customer, Address, Order, OrderItem, Payment, Delivery, Courier, Assignment, and History. Their canonical definitions, attributes, relationships, ownership, and life cycles are in [domain-model.md](domain-model.md).

## Core Processes
Order intake triggers payment authorization, warehouse preparation, delivery planning, courier assignment and acceptance, physical delivery, customer confirmation, and completion. Cancellation and exception handling are supporting processes. Detailed flows are in [business-processes.md](business-processes.md).

## Business Capabilities
| Capability | Outcome | Owning context |
|---|---|---|
| Order coordination | Valid delivery intent and overall progress | Order Management |
| Payment authorization | Funds availability decision | Payment Management |
| Fulfillment preparation | Package ready for courier collection | Warehouse Management |
| Delivery orchestration | Delivery work tracked to completion | Delivery Management |
| Courier management | Eligible courier availability maintained | Courier Management |
| Assignment | Suitable courier offered and committed | Assignment Management |
| Communication | Timely actor notification requested | Notification Integration |
| Location intelligence | Address and route information obtained | Map Integration |
| Operational support | Traceable investigation and correction | Support and Audit |

## Related Documents
[domain-model.md](domain-model.md), [business-processes.md](business-processes.md), [architecture.md](architecture.md).
