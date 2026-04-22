data "aws_lb" "this" {
  arn = var.alb_arn
}

locals {
  access_logs_enabled = try(data.aws_lb.this.access_logs[0].enabled, false)
}

resource "null_resource" "validation" {
  triggers = {
    alb_arn = var.alb_arn
  }

  provisioner "local-exec" {
    command = var.enforce_checks && !local.access_logs_enabled ? "exit 1" : "exit 0"
    on_failure = var.enforce_checks ? "fail" : "continue"
  }
}
