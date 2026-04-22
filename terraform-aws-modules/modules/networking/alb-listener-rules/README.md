# ALB Listener Rules Module

## Overview
Tier 1 Primitive module that creates AWS Application Load Balancer listener rules with support for path-based, host-based, and HTTP header-based routing.

## Module Architecture
- **Tier**: Primitive (Tier 1)
- **Dependencies**: Existing ALB listener (alb-listener module)
- **AWS Resources Created**:
  - `aws_lb_listener_rule` - Load Balancer Listener Rules

## Usage

```hcl
module "alb_listener_rules" {
  source = "../../modules/networking/alb-listener-rules"

  listener_arn = module.alb_listener.listener_arn

  rules = [
    {
      priority = 1
      actions = [
        {
          type             = "forward"
          target_group_arn = module.target_group_api.arn
        }
      ]
      conditions = [
        {
          path_pattern = {
            values = ["/api/*"]
          }
        }
      ]
    },
    {
      priority = 2
      actions = [
        {
          type             = "forward"
          target_group_arn = module.target_group_web.arn
        }
      ]
      conditions = [
        {
          host_header = {
            values = ["web.example.com"]
          }
        }
      ]
    }
  ]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| listener_arn | string | - | yes | ARN of the listener to attach rules to |
| rules | list(object) | [] | no | List of listener rules with priority, actions, and conditions |
| tags | map(string) | {} | no | Tags to apply to rules |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| rule_arns | list(string) | ARNs of the created rules |
| rule_ids | list(string) | IDs of the created rules |
| rules_count | number | Number of rules created |

## Requirements

- Terraform >= 1.7.0, < 2.0.0
- AWS Provider >= 5.40
- ALB listener already created (use `alb-listener` module)
- Target groups already created

## Notes

- This is a primitive module and should not reference other modules
- Rules are indexed by priority for easy management
- Supports path-based, host-based, HTTP method, and HTTP header conditions
- Actions support forward, redirect, and fixed-response types
