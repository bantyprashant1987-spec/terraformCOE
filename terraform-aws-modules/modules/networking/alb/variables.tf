variable "name" {
  description = "Name of the Application Load Balancer"
  type        = string
}

variable "internal" {
  description = "Whether the ALB is internal or internet-facing"
  type        = bool
  default     = false
}

variable "load_balancer_type" {
  description = "Type of load balancer (application or network)"
  type        = string
  default     = "application"
  validation {
    condition     = contains(["application", "network"], var.load_balancer_type)
    error_message = "Load balancer type must be 'application' or 'network'."
  }
}

variable "subnets" {
  description = "List of subnet IDs to attach to the ALB"
  type        = list(string)
}

variable "security_groups" {
  description = "List of security group IDs to attach to the ALB"
  type        = list(string)
  default     = []
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

variable "enable_http2" {
  description = "Enable HTTP/2"
  type        = bool
  default     = true
}

variable "enable_cross_zone_load_balancing" {
  description = "Enable cross-zone load balancing"
  type        = bool
  default     = true
}

variable "enable_access_logs" {
  description = "Enable access logging to S3"
  type        = bool
  default     = false
}

variable "access_logs_s3_bucket" {
  description = "S3 bucket for storing access logs"
  type        = string
  default     = ""
}

variable "access_logs_s3_prefix" {
  description = "S3 prefix for storing access logs"
  type        = string
  default     = "alb-logs"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
