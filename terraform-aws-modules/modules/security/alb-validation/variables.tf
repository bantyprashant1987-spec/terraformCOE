variable "alb_arn" {
  description = "ARN of the ALB to validate"
  type        = string
}

variable "check_https_listener" {
  description = "Check if HTTPS listener is configured"
  type        = bool
  default     = true
}

variable "check_access_logs" {
  description = "Check if access logs are enabled"
  type        = bool
  default     = true
}

variable "check_deletion_protection" {
  description = "Check if deletion protection is enabled"
  type        = bool
  default     = false
}

variable "enforce_checks" {
  description = "Whether to enforce validation checks (fail on violation)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
