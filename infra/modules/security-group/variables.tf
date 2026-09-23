variable "vpc_id" {
  description = "ID of the VPC where security groups will be created."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "container_ports" {
  description = "The port of the container that runs application"
  type        = list(string)
}