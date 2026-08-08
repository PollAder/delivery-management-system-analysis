# Non-Functional Requirements

## Purpose

Present the measurable quality requirements for reviewers and future verification planning. The authoritative wording remains in [OpenSpec](../.openspec/non-functional-requirements.md).

## Catalog

| ID | Category | Requirement | Target / Metric | Verification |
|---|---|---|---|---|
| NFR-001 | Availability | Availability | Customer read and command capabilities achieve 99.9% monthly availability; internal operational capabilities achieve 99.5%. | Monthly SLO measurement |
| NFR-002 | Performance | REST latency | Under normal load, 95% of non-provider-dependent reads complete within 300 ms and commands acknowledge within 500 ms; 99% complete within 1,000 ms. | Load and latency test |
| NFR-003 | Performance | Event latency | 99% of successfully published business events become available to healthy consumers within 5 seconds. | Load and latency test |
| NFR-004 | Recovery | Recovery objectives | Critical service state has RPO at most 5 minutes and RTO at most 60 minutes; recovery is tested at least twice yearly. | Backup/restore or disaster exercise |
| NFR-005 | Scalability | Scalability | Stateless processing scales horizontally to at least 10 times baseline throughput without architectural redesign; baseline is recorded before performance validation. | Capacity test |
| NFR-006 | Reliability | Reliability | No acknowledged Order command or accepted event is silently lost; duplicate processing produces no duplicate business effect. | Failure and duplicate-processing test |
| NFR-007 | Consistency | Consistency | Cross-service state normally converges within 30 seconds when dependencies are healthy; breaches are measurable and alerted. | Convergence monitoring |
| NFR-008 | Observability | Monitoring | Each service exposes health, saturation, traffic, error, latency, retry, dead-letter, and consumer-lag metrics with owned dashboards. | Telemetry/dashboard inspection |
| NFR-009 | Observability | Alerting | Critical user-flow failure and data-loss risk alert the on-call function within 5 minutes; alerts link to a runbook and avoid PII. | Telemetry/dashboard inspection |
| NFR-010 | Observability | Observability | 100% of ingress requests and events carry a Correlation ID; structured logs and traces permit end-to-end reconstruction within retention limits. | Telemetry/dashboard inspection |
| NFR-011 | Security | Security | All network traffic is encrypted; sensitive stored data is encrypted; critical vulnerabilities are remediated before release and high vulnerabilities within 30 days. | Security control test and review |
| NFR-012 | Security | Access control | Privileged access is reviewed quarterly; revoked access becomes ineffective within 15 minutes. | Security control test and review |
| NFR-013 | Capacity | Capacity protection | APIs apply rate limits and bounded queues; overload degrades predictably without corrupting accepted work. | Sustained/overload capacity test |
| NFR-014 | Audit | Audit | Required business and privileged actions are retrievable by aggregate and Correlation ID for the configured retention period, with integrity protection. | History retrieval and integrity test |
| NFR-015 | Capacity | Throughput | Before detailed design, approve a baseline of peak Orders per second, concurrent active Deliveries, events per second, and read/query mix. Capacity tests must sustain the approved peak for 60 minutes and 2 times peak for 15 minutes with no lost acknowledged work and with NFR-002/NFR-003 met. | Sustained/overload capacity test |
| NFR-016 | Resilience | Failure headroom | Loss of one service instance, Kafka broker within the selected replication design, or database availability-zone member must not reduce steady-state capacity below the approved peak. | Failure-injection and isolation test |
| NFR-017 | Resilience | Backpressure | When a downstream dependency is unavailable, queues remain bounded by documented limits, accepted durable work is preserved, and overload protection activates before any service exceeds 80% of its tested resource-saturation boundary for 10 consecutive minutes. | Failure-injection and isolation test |
| NFR-018 | Recovery | Backup verification | Automated backups are monitored daily, and a representative restoration is successfully tested at least quarterly with measured RPO/RTO evidence. | Backup/restore or disaster exercise |
| NFR-019 | Recovery | Disaster recovery | A documented regional/service disaster exercise is performed at least annually; results identify data loss, recovery time, dependency assumptions, and corrective owners. | Backup/restore or disaster exercise |
| NFR-020 | Data integrity | Data integrity | Automated reconciliation detects missing outbox publication, event sequence gaps, orphaned active Assignment/Courier reservations, and cancellation compensation older than its threshold; critical discrepancies alert within 5 minutes. | Reconciliation/control test |
| NFR-021 | Resilience | Provider resilience | Payment, Notification, or Map Provider failure must not exhaust shared worker/thread/connection capacity; each dependency has isolated timeouts, concurrency limits, circuit breakers, and health metrics. | Failure-injection and isolation test |
| NFR-022 | Maintainability | Maintainability | Every service has an accountable owner, runbook, dependency inventory, contract compatibility checks, deployment/rollback procedure, and dashboards before production readiness. | Readiness review |
| NFR-023 | Deployability | Deployability | A service can be deployed and rolled back independently without coordinated database access or mandatory simultaneous deployment of all consumers; breaking migrations use a documented expand/migrate/contract sequence. | Independent deployment/rollback test |
| NFR-024 | Testability | Testability | Automated tests cover every allowed and representative forbidden status transition, BR-001 through BR-038, duplicate commands/events, timeout ambiguity, and authorization boundaries before implementation is accepted. | Automated coverage evidence |
| NFR-025 | Observability | Log and trace performance | Observability collection must not add more than 5% to p95 service latency under approved peak load, and telemetry loss/sampling policy must preserve all errors and privileged actions. | Telemetry/dashboard inspection |
| NFR-026 | Data integrity | Time synchronization | Production hosts and managed components maintain clock offset within 100 ms of the approved time source; expiry and audit logic uses server time and alerts on breach. | Reconciliation/control test |
| NFR-027 | Privacy | Data retention enforcement | Approved retention/anonymization jobs complete within 24 hours of eligibility, report processed/failure counts, and alert if any overdue record remains beyond 48 hours. | Retention job evidence |
| NFR-028 | Accessibility | Accessibility boundary | No user interface is in current scope; any future Customer, Courier, Warehouse Employee, Support Operator, or Administrator interface requires measurable accessibility requirements before entering scope. | Scope gate review |
| NFR-029 | Configuration | Configuration safety | Runtime configuration is versioned, validated, environment-separated, auditable, and rollback-capable; an invalid change is rejected before affecting traffic. | Configuration validation/rollback test |
| NFR-030 | SLO governance | SLO measurement | Availability and latency SLOs define measurement points, eligible traffic, exclusions, and error-budget ownership before production readiness; dependency failures visible to users count unless an approved SLO explicitly states otherwise. | Approved SLO definition review |

## Pre-implementation gates

The peak Orders per second, concurrent active Deliveries, events per second, read/query mix, cost envelope, and related capacity baseline are **TBD — pre-implementation gate** under NFR-015. Exact retention periods are also **TBD — pre-implementation gate** under ADR-019. The table preserves every approved quantitative target and does not replace those unresolved decisions with invented values.

## Traceability

Quality requirements shape the [architecture overview](architecture-overview.md), [security controls](security.md), [database design](database-design.md), [messaging model](messaging.md), and the implementation release gates in the [final QA report](../FINAL_QA_REPORT.md).
