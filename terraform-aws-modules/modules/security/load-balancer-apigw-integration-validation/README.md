# Load Balancer API Gateway Integration Validation Module

## Overview
Tier 1 Primitive validation module that checks ALB support for API Gateway integration.

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| alb_arn | string | - | yes | ARN of the ALB to check |
| api_gateway_integration_enabled | bool | false | no | Whether API Gateway integration should be enabled |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| validation_passed | bool | Whether validation passed |
| api_gateway_support | bool | Whether ALB supports API Gateway integration |
