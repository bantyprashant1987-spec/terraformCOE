output "rule_arns" {
  description = "ARNs of the created rules"
  value       = [for rule in aws_lb_listener_rule.this : rule.arn]
}

output "rule_ids" {
  description = "IDs of the created rules"
  value       = [for rule in aws_lb_listener_rule.this : rule.id]
}

output "rules_count" {
  description = "Number of rules created"
  value       = length(aws_lb_listener_rule.this)
}
