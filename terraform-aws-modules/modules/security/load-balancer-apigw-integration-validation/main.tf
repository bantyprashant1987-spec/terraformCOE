data "aws_lb" "this" {
  arn = var.alb_arn
}

locals {
  is_alb = data.aws_lb.this.load_balancer_type == "application"
}

resource "null_resource" "validation" {
  triggers = {
    alb_arn = var.alb_arn
  }

  provisioner "local-exec" {
    command = "exit 0"
    on_failure = "continue"
  }
}
