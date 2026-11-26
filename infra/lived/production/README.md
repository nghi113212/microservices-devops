# Production Environment

This directory deploys the production instance of the microservices application using the network created by the shared stack. It provisions production-specific security groups, an internet-facing Application Load Balancer, a private Amazon MSK cluster, and ECS Fargate services that receive traffic through the load balancer.

Production enables CloudWatch alarms for high ECS CPU usage, unhealthy ALB targets, and ALB 5xx responses. It also creates the CloudWatch overview dashboard, providing visibility into service capacity, task health, load-balancer traffic, response time, and errors.

