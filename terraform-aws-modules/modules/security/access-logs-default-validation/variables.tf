variable "alb_arn" {
  description = "ARN of the ALB to check"
  type        = string
}

variable "enforce_checks" {
  description = "Whether to fail if access logs are not enabled"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
