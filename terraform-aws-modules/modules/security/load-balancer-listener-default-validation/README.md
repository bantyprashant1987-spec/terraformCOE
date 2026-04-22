# Load Balancer Listener Default Validation Module

## Overview
Tier 1 Primitive validation module that checks ALB listener default action configuration.

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| listener_arn | string | - | yes | ARN of the listener to check |
| check_default_action | bool | true | no | Check if default action is properly configured |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| validation_passed | bool | Whether validation passed |
| default_action_type | string | Type of default action |
