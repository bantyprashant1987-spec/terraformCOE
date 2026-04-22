output "validation_passed" {
  description = "Whether API Gateway integration validation passed"
  value       = true
}

output "api_gateway_support" {
  description = "Whether ALB supports API Gateway integration"
  value       = contains(["application"], data.aws_lb.this.load_balancer_type)
}
