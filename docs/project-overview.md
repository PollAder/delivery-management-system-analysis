# Project Overview

## What This Project Models

This portfolio system-analysis project models a Delivery Management System that coordinates an Order from Customer intent through Payment authorization, warehouse preparation, Courier Assignment, pickup, handoff, explicit receipt confirmation, and completion.

The challenge is distributed ownership: Payment, preparation, Delivery, Courier, and Assignment facts belong to different services and may temporarily diverge. The design therefore makes state authority, safe retries, concurrency, failure recovery, and traceability explicit.

## Scope

Included capabilities are Order coordination, Payment authorization/reconciliation/voiding, preparation, Courier availability/reservation, Assignment, Delivery execution/confirmation, notification delivery, map-provider isolation, service-local History, and operational reconciliation.

Pricing, settlement, refunds, inventory, route optimization, user interfaces, production infrastructure, and physical deployment topology are outside scope. See the authoritative [scope](../.openspec/scope.md).

## Repository Deliverables

- Business requirements, functional requirements, Business Rules, NFRs, processes, statuses, and assumptions.
- Eight-service microservice architecture with ADRs and C4 views.
- OpenAPI 3.1 and AsyncAPI 3.0 contracts.
- PostgreSQL 16+ persistence design and ERDs.
- BPMN, sequence diagrams, HTTP/Postman examples, and traceable scenarios.
- Independent validation reports and transparent release gates.

## Recommended Reading

Start with the root [README](../README.md) or the [portfolio walkthrough](../PORTFOLIO_WALKTHROUGH.md), then review [business requirements](business-requirements.md), [architecture](architecture-overview.md), and the executable contracts.

