output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC."
  value       = aws_vpc.main.cidr_block
}

output "public_route_table_id" {
  description = "ID of the public route table (already has a 0.0.0.0/0 route to the Internet Gateway)."
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table. Use this to add a NAT Gateway route later without touching this module."
  value       = aws_route_table.private[*].id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway attached to the VPC."
  value       = aws_internet_gateway.main.id
}

output "private_subnet_ids" {
  description = "List of private subnet ids"
  value       = aws_subnet.private[*].id
}

output "public_subnet_ids" {
  description = "List of public subnet ids"
  value       = aws_subnet.public[*].id
}

output "subnet_ids_and_its_az" {
  description = "List of availability zones used in the VPC."
  value = {
    public = {
      for subnet in aws_subnet.public :
      subnet.id => subnet.availability_zone
    }
    private = {
      for subnet in aws_subnet.private :
      subnet.id => subnet.availability_zone
    }
  }
}