variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
}

variable "owner" {
  description = "Owner of the resources"
  type        = string
}

variable "state_bucket_name" {
  description = "S3 bucket name for storing Terraform state"
  type        = string
}

variable "kafka_version" {
  description = "Version of Kafka"
  type        = string
}

variable "number_of_broker_nodes" {
  type = number
}

variable "broker_size" {
  type = string
}

variable "volume_size" {
  type = number
}