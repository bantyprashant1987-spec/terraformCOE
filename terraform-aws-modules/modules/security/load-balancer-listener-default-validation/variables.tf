variable "listener_arn" {
  description = "ARN of the listener to check"
  type        = string
}

variable "check_default_action" {
  description = "Check if default action is properly configured"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
