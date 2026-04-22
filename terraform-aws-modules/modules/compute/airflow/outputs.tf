output "cluster_name" {
  description = "Airflow cluster name"
  value       = aws_autoscaling_group.this.name
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.this.name
}

output "asg_arn" {
  description = "Auto Scaling Group ARN"
  value       = aws_autoscaling_group.this.arn
}

output "launch_template_id" {
  description = "Launch template ID"
  value       = aws_launch_template.this.id
}

output "iam_role_arn" {
  description = "IAM role ARN for Airflow instances"
  value       = try(aws_iam_role.this[0].arn, "")
}
