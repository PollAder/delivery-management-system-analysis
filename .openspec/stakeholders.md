# Stakeholders

## Purpose
Describe stakeholder responsibilities, interactions, and permissions.

## Scope
Human actors and external system stakeholders that interact with or govern the system.

## Assumptions
- Authentication establishes identity; authorization is role- and resource-based.
- Least privilege applies to every actor.

## Stakeholders
| Stakeholder | Responsibilities and interactions | Permissions |
|---|---|---|
| Customer | Supplies delivery details, creates an Order, tracks progress, requests eligible cancellation, confirms receipt. | Read and act only on own Orders and Deliveries; manage own delivery Addresses. |
| Warehouse Employee | Prepares an authorized Order and reports readiness or preparation failure. | View fulfillment details assigned to the employee's warehouse; update preparation state only. |
| Courier | Reviews offered Assignment, accepts or declines it, collects and delivers the Order. | View minimum necessary recipient and route data for assigned work; update only own Assignment and Delivery actions. |
| Support Operator | Investigates failures, assists Customers and Couriers, records justified operational interventions. | Read operational records; perform explicitly allowed corrective commands with reason; cannot administer access. |
| Administrator | Manages access, operational configuration, and governance. | Manage roles and configuration; view audits; business-state overrides require separately authorized support action and reason. |
| Business Owner | Defines outcomes, priorities, and policy; accepts requirements. | Read all specifications and approved aggregate reporting; no implied production mutation rights. |
| Development Team | Builds conforming artifacts and services. | Development/test access; production access only through controlled operational roles. |
| Operations Team | Monitors, responds to incidents, restores service. | Operational telemetry and controlled recovery actions; no unrestricted PII access. |
| Compliance/Security Reviewer | Reviews privacy, access, retention, and audit controls. | Read specifications, security evidence, and redacted audit information. |
| Payment Provider | Authorizes payment and returns authoritative provider outcomes. | Authenticated machine access limited to payment integration. |
| Notification Service | Delivers customer/courier messages requested by the system. | Receives minimum notification payload; no business-state mutation. |
| Map Provider | Supplies geocoding, distance, and route estimates. | Receives necessary location data only; no business-state mutation. |

## Related Documents
[security.md](security.md), [business-processes.md](business-processes.md), [integrations.md](integrations.md).
