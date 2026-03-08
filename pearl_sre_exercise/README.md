
# Drafty Bird – Production Deployment (SRE Exercise)

Estimated design time: ~2 hours

Application source:
https://github.com/pearlscore/drafty-bird

---

# Overview

This repository demonstrates how I would deploy and operate the Drafty Bird application
as a small production-ready public service.

The focus of this design is:

- reliability
- operational simplicity
- clear observability
- safe deployments
- fast incident recovery

The application already exposes:

- `/healthz`
- `/readyz`
- Prometheus metrics
- OpenTelemetry traces
- structured logs
- optional chaos injection

Because the service is a **single containerized application**, the architecture prioritizes
simplicity and reliability over platform complexity.

---

# Architecture

Cloud: AWS  
IaC: Terraform  
Compute: ECS Fargate  
Traffic: Route53 → ALB → ECS Service  
Persistence: EFS (SQLite)  
Observability: CloudWatch Logs, Prometheus metrics, AWS X-Ray

Terraform files are illustrative and focus on architecture design rather than
full production provisioning.

---

# Architecture Diagram (C4 style)

```mermaid
flowchart TD

Client[User / Browser]

DNS[Route53]

ALB[Application Load Balancer]

TaskA[ECS Task Drafty Bird AZ-a]
TaskB[ECS Task Drafty Bird AZ-b]

EFS[(EFS Storage SQLite)]

Logs[CloudWatch Logs]
Metrics[Prometheus Metrics]
Traces[AWS X-Ray]

Client --> DNS
DNS --> ALB
ALB --> TaskA
ALB --> TaskB

TaskA --> EFS
TaskB --> EFS

TaskA --> Logs
TaskB --> Logs

TaskA --> Metrics
TaskB --> Metrics

TaskA --> Traces
TaskB --> Traces
```

---

# Traffic Flow

Client
↓
Route53
↓
HTTPS (ACM)
↓
Application Load Balancer
↓
Target Group
↓
ECS Service
↓
Drafty Bird container

Health checks:

`/readyz`

Only healthy containers receive traffic.

---

# Deployment Design

Service runs as ECS Fargate.

Configuration:

Tasks: 2  
AZs: 2  
CPU: 512  
Memory: 1GB  
Networking: private subnets  
Ingress: public ALB

Benefits:

- Multi-AZ availability
- Automatic container restart
- Simple scaling
- Minimal operational overhead

---

# Health Strategy

Endpoints:

`/healthz` → container liveness

`/readyz` → readiness for ALB

If readiness fails:

- ALB removes instance from rotation
- ECS replaces the task automatically

This provides automatic self-healing.

---

# Observability

## Metrics

Key metrics monitored:

- http_requests_total
- http_request_duration_seconds
- drafty_bird_games_started_total
- drafty_bird_games_completed_total
- drafty_bird_high_score
- drafty_bird_chaos_injections_total

Example queries:

Request rate

sum(rate(http_requests_total[5m]))

Error rate

sum(rate(http_requests_total{status=~"5.."}[5m]))

P95 latency

histogram_quantile(
0.95,
sum(rate(http_request_duration_seconds_bucket[5m])) by (le)
)

---

## Tracing

OpenTelemetry traces are exported via ADOT collector to AWS X-Ray.

This helps investigate:

- slow endpoints
- latency spikes
- chaos injection effects

---

## Logs

Structured JSON logs include:

- request_id
- route
- latency
- status

Logs shipped to CloudWatch Logs.

Logs and traces can be correlated using request_id.

---

# Deployment Safety

Rolling ECS deployments.

minimumHealthyPercent = 100  
maximumPercent = 200

Deployment circuit breaker enabled.

If new tasks fail health checks:

automatic rollback occurs.

---

# Failure Recovery

Container crash
→ ECS restarts task

Failed deployment
→ rollback to previous task definition

Availability zone failure
→ service continues in other AZ

Storage failure
→ application falls back to in‑memory mode

Chaos injection
→ detected via metrics

---

# Example Alerts

High error rate

error_rate > 5% for 10 minutes

High latency

p95 latency > 750ms

No healthy tasks

ECSHealthyTasks < 1

Chaos injection active

drafty_bird_chaos_injections_total > 0

---

# On‑Call Runbook

When alerted:

1. Check ALB target health
2. Check ECS service events
3. Inspect dashboards
4. Look at recent deployments
5. Review logs
6. Inspect traces

If deployment caused issue:

rollback ECS service to previous task definition.

---

# Key Design Trade‑offs

Why ECS instead of Kubernetes?

The service is a single container workload and does not justify
the operational overhead of running Kubernetes.

ECS Fargate provides high availability with lower complexity.

Why EFS?

SQLite data must survive container restarts.

Why ALB?

ALB provides simple HTTP routing with lower cost than API Gateway.

---

# If I Had More Time

- Blue/green deployments with CodeDeploy
- Web Application Firewall
- SLO dashboards and error budgets
- Synthetic monitoring
- Load testing
- Chaos experiments
- Capacity planning

---

# Repository Structure

terraform/
  main.tf
  networking.tf
  ecs.tf
  alb.tf

docs/
  architecture.md
  alerts.md
  runbook.md

.github/workflows/
  deploy.yml

README.md
