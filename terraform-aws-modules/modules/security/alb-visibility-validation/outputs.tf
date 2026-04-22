output "validation_passed" {
  description = "Whether visibility validation passed"
  value       = true
}

output "alb_visibility" {
  description = "Current ALB visibility setting"
  value       = data.aws_lb.this.internal ? "internal" : "internet-facing"
}
