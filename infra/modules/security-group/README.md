# Network security-groups module

Creates three security groups within a VPC: one for the public ALB, one for ECS tasks, and one for the MSK cluster. It establishes the intended traffic path: internet clients can reach the ALB on HTTP port 80, the ALB can reach ECS tasks only on the configured container ports, and ECS tasks can reach MSK on port 9098 for IAM-authenticated Kafka traffic.

All three security groups allow outbound traffic. ECS inbound rules reference the ALB security group rather than a CIDR range, and MSK inbound rules reference the ECS security group, limiting inbound access to the associated layer.

