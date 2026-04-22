# ALB Listener Module

## Overview
Tier 1 Primitive module that creates an AWS Application Load Balancer listener with support for HTTP and HTTPS protocols.

## Module Architecture
- **Tier**: Primitive (Tier 1)
- **Dependencies**: Existing ALB (alb module)
- **AWS Resources Created**:
  - `aws_lb_listener` - Load Balancer Listener

## Usage

```hcl
module "alb_listener" {
  source = "../../modules/networking/alb-listener"

  load_balancer_arn      = module.alb.alb_arn
  port                   = 443
  protocol               = "HTTPS"
  ssl_policy             = "ELBSecurityPolicy-TLS-1-2-2017-01"
  certificate_arn        = "arn:aws:acm:region:account:certificate/id"
  default_target_group_arn = module.target_group.arn

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| load_balancer_arn | string | - | yes | ARN of the load balancer |
| port | number | - | yes | Port on which the load balancer listens (1-65535) |
| protocol | string | HTTP | no | Protocol for connections (HTTP, HTTPS) |
| ssl_policy | string | ELBSecurityPolicy-TLS-1-2-2017-01 | no | SSL Policy for HTTPS listener |
| certificate_arn | string | "" | no | ARN of the default SSL certificate for HTTPS listener |
| default_target_group_arn | string | - | yes | ARN of the target group to route traffic to |
| tags | map(string) | {} | no | Tags to apply to listener |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| listener_arn | string | ARN of the listener |
| listener_id | string | ID of the listener |
| listener_port | number | Port on which the listener is listening |
| listener_protocol | string | Protocol of the listener |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- ALB already created (use `alb` module)
- Target group already created
- SSL certificate (if using HTTPS)

## Notes

- This is a primitive module and should not reference other modules
- For advanced routing rules, use the `alb-listener-rules` module
- HTTPS requires valid certificate_arn to be provided
