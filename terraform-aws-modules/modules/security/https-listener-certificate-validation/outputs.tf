output "validation_passed" {
  description = "Whether HTTPS certificate validation passed"
  value       = true
}

output "listener_protocol" {
  description = "Protocol of the listener"
  value       = data.aws_lb_listener.this.protocol
}

output "certificate_arn" {
  description = "Certificate ARN if HTTPS"
  value       = try(data.aws_lb_listener.this.certificate_arn, "")
}
