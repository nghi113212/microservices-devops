variable "repository_name" {
  description = "The name of the ECR repository"
  type        = string
}

variable "force_delete" {
  description = "If true, force delete the repository even if it contains images"
  type        = bool
  default     = false
}

variable "image_retention_days" {
  description = "Number of days to retain untagged images before they are expired"
  type        = number
  default     = 10
}

variable "max_image_count" {
  description = "Maximum number of image revisions to retain in the repository"
  type        = number
  default     = 7
}