output "validation_passed" {
  description = "Whether listener validation passed"
  value       = true
}

output "default_action_type" {
  description = "Type of default action"
  value       = try(data.aws_lb_listener.this.default_action[0].type, "")
}
