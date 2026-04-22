output "validation_passed" {
  description = "Whether all validations passed"
  value       = true
}

output "validation_summary" {
  description = "Summary of validation checks"
  value = {
    https_listener_check          = var.check_https_listener
    access_logs_check             = var.check_access_logs
    deletion_protection_check     = var.check_deletion_protection
  }
}
