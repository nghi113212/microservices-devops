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

variable "services" {
  description = "ECS services"
  type = map(object({
    port               = number
    priority           = number
    path               = string
    image              = string
    database_uri       = string
    cpu                = number
    memory             = number
    desired_count      = number
    msk_enabled        = bool
    msk_topic_actions  = list(string)
    msk_group_actions  = list(string)
    min_capacity       = number
    max_capacity       = number
    cpu_target         = number
    scale_in_cooldown  = number
    scale_out_cooldown = number
  }))
}