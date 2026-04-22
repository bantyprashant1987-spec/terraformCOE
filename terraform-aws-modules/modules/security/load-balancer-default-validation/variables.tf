variable "alb_arn" {
  description = "ARN of the ALB to check"
  type        = string
}

variable "check_deletion_protection" {
  description = "Check if deletion protection is enabled"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
