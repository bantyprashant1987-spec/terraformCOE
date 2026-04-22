data "aws_lb_listener" "this" {
  arn = var.listener_arn
}

locals {
  is_https = data.aws_lb_listener.this.protocol == "HTTPS"
  has_cert = try(data.aws_lb_listener.this.certificate_arn != "", false)
  check_passed = !var.enforce_https || (local.is_https && local.has_cert)
}

resource "null_resource" "validation" {
  triggers = {
    listener_arn = var.listener_arn
  }

  provisioner "local-exec" {
    command = !local.check_passed ? "exit 1" : "exit 0"
    on_failure = "continue"
  }
}
