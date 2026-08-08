# Non-Functional Requirements

## Purpose
Define measurable quality targets for the future system.

## Scope
Availability, latency, recovery, scalability, reliability, security, monitoring, and observability.

## Assumptions
- Targets apply to production under defined normal load and exclude approved maintenance unless stated.
- Load profiles and cost constraints will be refined before implementation.

## Requirements
- **NFR-001 Availability:** Customer read and command capabilities achieve 99.9% monthly availability; internal operational capabilities achieve 99.5%.
- **NFR-002 REST latency:** Under normal load, 95% of non-provider-dependent reads complete within 300 ms and commands acknowledge within 500 ms; 99% complete within 1,000 ms.
- **NFR-003 Event latency:** 99% of successfully published business events become available to healthy consumers within 5 seconds.
- **NFR-004 Recovery objectives:** Critical service state has RPO at most 5 minutes and RTO at most 60 minutes; recovery is tested at least twice yearly.
- **NFR-005 Scalability:** Stateless processing scales horizontally to at least 10 times baseline throughput without architectural redesign; baseline is recorded before performance validation.
- **NFR-006 Reliability:** No acknowledged Order command or accepted event is silently lost; duplicate processing produces no duplicate business effect.
- **NFR-007 Consistency:** Cross-service state normally converges within 30 seconds when dependencies are healthy; breaches are measurable and alerted.
- **NFR-008 Monitoring:** Each service exposes health, saturation, traffic, error, latency, retry, dead-letter, and consumer-lag metrics with owned dashboards.
- **NFR-009 Alerting:** Critical user-flow failure and data-loss risk alert the on-call function within 5 minutes; alerts link to a runbook and avoid PII.
- **NFR-010 Observability:** 100% of ingress requests and events carry a Correlation ID; structured logs and traces permit end-to-end reconstruction within retention limits.
- **NFR-011 Security:** All network traffic is encrypted; sensitive stored data is encrypted; critical vulnerabilities are remediated before release and high vulnerabilities within 30 days.
- **NFR-012 Access control:** Privileged access is reviewed quarterly; revoked access becomes ineffective within 15 minutes.
- **NFR-013 Capacity protection:** APIs apply rate limits and bounded queues; overload degrades predictably without corrupting accepted work.
- **NFR-014 Audit:** Required business and privileged actions are retrievable by aggregate and Correlation ID for the configured retention period, with integrity protection.
- **NFR-015 Throughput:** Before detailed design, approve a baseline of peak Orders per second, concurrent active Deliveries, events per second, and read/query mix. Capacity tests must sustain the approved peak for 60 minutes and 2 times peak for 15 minutes with no lost acknowledged work and with NFR-002/NFR-003 met.
- **NFR-016 Failure headroom:** Loss of one service instance, Kafka broker within the selected replication design, or database availability-zone member must not reduce steady-state capacity below the approved peak.
- **NFR-017 Backpressure:** When a downstream dependency is unavailable, queues remain bounded by documented limits, accepted durable work is preserved, and overload protection activates before any service exceeds 80% of its tested resource-saturation boundary for 10 consecutive minutes.
- **NFR-018 Backup verification:** Automated backups are monitored daily, and a representative restoration is successfully tested at least quarterly with measured RPO/RTO evidence.
- **NFR-019 Disaster recovery:** A documented regional/service disaster exercise is performed at least annually; results identify data loss, recovery time, dependency assumptions, and corrective owners.
- **NFR-020 Data integrity:** Automated reconciliation detects missing outbox publication, event sequence gaps, orphaned active Assignment/Courier reservations, and cancellation compensation older than its threshold; critical discrepancies alert within 5 minutes.
- **NFR-021 Provider resilience:** Payment, Notification, or Map Provider failure must not exhaust shared worker/thread/connection capacity; each dependency has isolated timeouts, concurrency limits, circuit breakers, and health metrics.
- **NFR-022 Maintainability:** Every service has an accountable owner, runbook, dependency inventory, contract compatibility checks, deployment/rollback procedure, and dashboards before production readiness.
- **NFR-023 Deployability:** A service can be deployed and rolled back independently without coordinated database access or mandatory simultaneous deployment of all consumers; breaking migrations use a documented expand/migrate/contract sequence.
- **NFR-024 Testability:** Automated tests cover every allowed and representative forbidden status transition, BR-001 through BR-038, duplicate commands/events, timeout ambiguity, and authorization boundaries before implementation is accepted.
- **NFR-025 Log and trace performance:** Observability collection must not add more than 5% to p95 service latency under approved peak load, and telemetry loss/sampling policy must preserve all errors and privileged actions.
- **NFR-026 Time synchronization:** Production hosts and managed components maintain clock offset within 100 ms of the approved time source; expiry and audit logic uses server time and alerts on breach.
- **NFR-027 Data retention enforcement:** Approved retention/anonymization jobs complete within 24 hours of eligibility, report processed/failure counts, and alert if any overdue record remains beyond 48 hours.
- **NFR-028 Accessibility boundary:** No user interface is in current scope; any future Customer, Courier, Warehouse Employee, Support Operator, or Administrator interface requires measurable accessibility requirements before entering scope.
- **NFR-029 Configuration safety:** Runtime configuration is versioned, validated, environment-separated, auditable, and rollback-capable; an invalid change is rejected before affecting traffic.
- **NFR-030 SLO measurement:** Availability and latency SLOs define measurement points, eligible traffic, exclusions, and error-budget ownership before production readiness; dependency failures visible to users count unless an approved SLO explicitly states otherwise.

## Related Documents
[architecture.md](architecture.md), [security.md](security.md), [messaging-guidelines.md](messaging-guidelines.md).
