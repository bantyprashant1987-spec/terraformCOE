variable "alb_arn" {
  description = "ARN of the ALB to check"
  type        = string
}

variable "allowed_visibility" {
  description = "Allowed visibility: internal or internet-facing"
  type        = string
  default     = "internet-facing"
}

variable "enforce_checks" {
  description = "Whether to fail if visibility check fails"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
