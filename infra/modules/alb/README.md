# Application Load Balancer module

Creates an internet-facing Application Load Balancer (ALB) for the microservices platform. It creates one HTTP target group per entry in services, forwards the default listener action to the frontend target group, and adds path-based listener rules for every other service.
