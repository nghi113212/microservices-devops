# CloudWatch monitoring module

Optionally creates CloudWatch alarms and an operational dashboard for the ECS services and their Application Load Balancer. Feature flags let callers enable CPU alarms, unhealthy-target alarms, ALB 5xx alarms, and the dashboard independently.

The dashboard shows ECS CPU and memory utilization, desired versus running task counts, ALB request volume and response time, ALB 5xx errors, and healthy/unhealthy target counts. CPU alarms trigger after five consecutive one-minute periods above 80%; ALB and target-health alarms trigger after one one-minute breach.

