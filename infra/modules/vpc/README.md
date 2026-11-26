# Virtual Private Cloud module

Creates the base network for an environment: a VPC with DNS support and hostnames enabled, an Internet Gateway, public and private subnets across the supplied Availability Zones, and route tables.

Public subnets automatically assign public IP addresses and share a route table with a default route to the Internet Gateway. Private subnets do not assign public IP addresses and each receives its own route table. The module does not create NAT gateways or private-subnet default routes; the exported private route-table IDs allow those to be added by the caller when needed.

