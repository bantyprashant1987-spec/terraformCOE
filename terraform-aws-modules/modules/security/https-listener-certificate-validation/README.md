# HTTPS Listener Certificate Validation Module

## Overview
Tier 1 Primitive validation module that checks if listener is HTTPS with valid certificate.

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| listener_arn | string | - | yes | ARN of the listener to check |
| enforce_https | bool | true | no | Whether to enforce HTTPS |
| tags | map(string) | {} | no | Tags to apply |

## Outputs

| Name | Type | Description |
|------|------|-------------|
| validation_passed | bool | Whether validation passed |
| listener_protocol | string | Protocol of the listener |
| certificate_arn | string | Certificate ARN if HTTPS |
