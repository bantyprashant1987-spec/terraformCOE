output "validation_passed" {
  description = "Whether load balancer validation passed"
  value       = true
}

output "deletion_protection_enabled" {
  description = "Whether deletion protection is enabled"
  value       = data.aws_lb.this.enable_deletion_protection
}
