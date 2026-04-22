# Data source to fetch ALB details for validation
data "aws_lb" "this" {
  arn = var.alb_arn
}

# Validation checks
locals {
  https_enabled        = contains(["HTTPS"], data.aws_lb.this.load_balancer_type)
  access_logs_enabled  = data.aws_lb.this.access_logs[0].enabled
  deletion_protected   = data.aws_lb.this.enable_deletion_protection

  all_checks_passed = (
    (var.check_https_listener ? local.https_enabled : true) &&
    (var.check_access_logs ? local.access_logs_enabled : true) &&
    (var.check_deletion_protection ? local.deletion_protected : true)
  )
}

resource "null_resource" "validation" {
  triggers = {
    alb_arn = var.alb_arn
  }

  provisioner "local-exec" {
    command = var.enforce_checks && !local.all_checks_passed ? "exit 1" : "exit 0"
    on_failure = var.enforce_checks ? "fail" : "continue"
  }
}
