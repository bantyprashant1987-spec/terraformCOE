data "aws_lb" "this" {
  arn = var.alb_arn
}

locals {
  alb_visibility = data.aws_lb.this.internal ? "internal" : "internet-facing"
  visibility_matches = local.alb_visibility == var.allowed_visibility
}

resource "null_resource" "validation" {
  triggers = {
    alb_arn = var.alb_arn
  }

  provisioner "local-exec" {
    command = var.enforce_checks && !local.visibility_matches ? "exit 1" : "exit 0"
    on_failure = var.enforce_checks ? "fail" : "continue"
  }
}
