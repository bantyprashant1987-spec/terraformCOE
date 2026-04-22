data "aws_lb_listener" "this" {
  arn = var.listener_arn
}

resource "null_resource" "validation" {
  triggers = {
    listener_arn = var.listener_arn
  }

  provisioner "local-exec" {
    command = "exit 0"
    on_failure = "continue"
  }
}
