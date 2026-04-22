output "validation_passed" {
  description = "Whether access logs validation passed"
  value       = true
}

output "access_logs_enabled" {
  description = "Whether access logs are enabled on ALB"
  value       = try(data.aws_lb.this.access_logs[0].enabled, false)
}

output "access_logs_bucket" {
  description = "S3 bucket for access logs"
  value       = try(data.aws_lb.this.access_logs[0].bucket, "")
}
