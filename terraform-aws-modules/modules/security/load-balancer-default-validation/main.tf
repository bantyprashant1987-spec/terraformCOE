data "aws_lb" "this" {
  arn = var.alb_arn
}

locals {
  deletion_protected = data.aws_lb.this.enable_deletion_protection
}

resource "null_resource" "validation" {
  triggers = {
    alb_arn = var.alb_arn
  }

  provisioner "local-exec" {
    command = var.check_deletion_protection && !local.deletion_protected ? "exit 1" : "exit 0"
    on_failure = "continue"
  }
}
