output "alb_id" {
  description = "ID of the Application Load Balancer"
  value       = aws_lb.this.id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.this.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.this.zone_id
}

output "alb_security_groups" {
  description = "Security groups attached to the ALB"
  value       = aws_lb.this.security_groups
}

output "alb_subnets" {
  description = "Subnets attached to the ALB"
  value       = aws_lb.this.subnets
}
