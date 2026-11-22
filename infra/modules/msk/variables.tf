variable "environment" {
  description = "This is the environment for the MSK cluster"
  type        = string
}

variable "subnet_ids" {
  description = "This is the list of subnet IDs for the MSK cluster"
  type        = list(string)
}

variable "msk_sg_id" {
  description = "This is the security group ID for the MSK cluster"
  type        = string
}

variable "kafka_version" {
  description = "Version of Kafka"
  type        = string
}

variable "number_of_broker_nodes" {
  description = "Number of broker nodes"
  type        = number
}

variable "broker_size" {
  description = "Kafka Instance type"
  type        = string
}

variable "volume_size" {
  description = "Size of volume per broker"
  type        = number
}