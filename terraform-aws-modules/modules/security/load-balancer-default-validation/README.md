# Load Balancer Default Validation Module

## Overview
Tier 1 Primitive validation module that checks ALB deletion protection and default settings.

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| alb_arn | string | - | yes | ARN of the ALB to check |
| check_deletion_protection | bool | false | no | Check if deletion protection is enabled |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| validation_passed | bool | Whether validation passed |
| deletion_protection_enabled | bool | Whether deletion protection is enabled |
