variable "alb_arn" {
  description = "ARN of the ALB to check"
  type        = string
}

variable "api_gateway_integration_enabled" {
  description = "Whether API Gateway integration should be enabled"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
