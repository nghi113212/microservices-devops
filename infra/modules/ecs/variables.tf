variable "environment" {
  description = "This is the environment of ECS"
  type        = string
}

variable "services" {
  description = "ECS services"
  type = map(object({
    port          = number
    priority      = number
    path          = string
    image         = string
    database_uri  = string
    cpu           = number
    memory        = number
    desired_count = number
    msk_enabled   = bool
    msk_topic_actions = list(string)
    msk_group_actions = list(string)

    # Auto Scaling
    min_capacity      = number
    max_capacity      = number
    cpu_target        = number
    scale_in_cooldown = number
    scale_out_cooldown = number
  }))
}

variable "msk_cluster_arn" {
  description = "ARN of Kafka Cluster"
  type = string
}

variable "msk_topic_arn_prefix" {
  type = string
}

variable "msk_group_arn_prefix" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "ecs_sg_id" {
  type = string
}

variable "target_group_arns" {
  type = map(string)
}

variable "brokers_sasl_iam" {
  type = string
}