variable "environment" {
  description = "Deployment Environment"
  type        = string
}

variable "alb_sg_id" {
  description = "ALB security group ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of IDs of public subnet"
  type        = list(string)
}

variable "services" {
  description = "Microservices to deploy"

  type = map(object({
    port     = number
    priority = number
    path     = string
  }))
}

variable "vpc_id" {
  type = string
}