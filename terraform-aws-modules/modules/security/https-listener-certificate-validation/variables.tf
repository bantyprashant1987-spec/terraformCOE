variable "listener_arn" {
  description = "ARN of the listener to check"
  type        = string
}

variable "enforce_https" {
  description = "Whether to enforce HTTPS"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
