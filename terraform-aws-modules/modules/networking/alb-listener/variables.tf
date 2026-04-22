variable "load_balancer_arn" {
  description = "ARN of the load balancer"
  type        = string
}

variable "port" {
  description = "Port on which the load balancer listens"
  type        = number
  validation {
    condition     = var.port > 0 && var.port < 65536
    error_message = "Port must be between 1 and 65535."
  }
}

variable "protocol" {
  description = "Protocol for connections from clients to the load balancer (HTTP, HTTPS)"
  type        = string
  default     = "HTTP"
  validation {
    condition     = contains(["HTTP", "HTTPS"], var.protocol)
    error_message = "Protocol must be 'HTTP' or 'HTTPS'."
  }
}

variable "ssl_policy" {
  description = "Name of the SSL Policy for HTTPS listener"
  type        = string
  default     = "ELBSecurityPolicy-TLS-1-2-2017-01"
}

variable "certificate_arn" {
  description = "ARN of the default SSL certificate for HTTPS listener"
  type        = string
  default     = ""
}

variable "default_target_group_arn" {
  description = "ARN of the target group to route traffic to"
  type        = string
}

variable "tags" {
  description = "Tags to apply to listener"
  type        = map(string)
  default     = {}
}
