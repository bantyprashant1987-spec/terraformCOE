# terraform-aws-infra

**Enterprise Terraform Deployment Layer**

Environment-specific infrastructure orchestration consuming versioned modules from `terraform-aws-modules`. This repository handles multi-environment, multi-region deployments with isolated state management and strict access controls.

## Repository Architecture

### Two-Repo Strategy

```
terraform-aws-modules (Library) ← Versioned, reusable, no environment knowledge
                    ↓
terraform-aws-infra (Deployment) ← Environment-specific, consumes library modules
```

### State Isolation

Each environment + region combination has isolated state:

```
s3://acme-tfstate-dev-aps1/
  ├── terraform.tfstate (with versioning & access logging)
  └── DynamoDB table: terraform-lock

s3://acme-tfstate-stg-aps1/
  ├── terraform.tfstate
  └── DynamoDB table: terraform-lock

s3://acme-tfstate-prod-aps1/
  ├── terraform.tfstate
  └── DynamoDB table: terraform-lock
```

## Directory Structure

```
terraform-aws-infra/
├── environments/
│   ├── dev/
│   │   └── ap-south-1/
│   │       ├── main.tf              # Terraform configuration
│   │       ├── variables.tf          # Input variables
│   │       ├── outputs.tf            # Outputs
│   │       ├── versions.tf           # Provider & Terraform versions
│   │       ├── terraform.tfvars      # Environment-specific values
│   │       └── .terraform.lock.hcl   # Provider lock file (git ignored)
│   ├── stg/
│   │   └── ap-south-1/
│   │       └── (same structure)
│   └── prod/
│       └── ap-south-1/
│           └── (same structure)
└── README.md (this file)
```

## Environment Isolation

### Execution Points

Each environment/region folder is a **separate execution scope** with:

1. **Isolated Terraform State** - Different S3 bucket per environment
2. **DynamoDB Locking** - Prevents concurrent modifications
3. **Independent Variables** - Per-environment terraform.tfvars
4. **No Cross-Environment Apply** - Always apply at environment/region level

### Never Do This ❌

```bash
# DON'T apply from root folder
cd terraform-aws-infra && terraform apply

# DON'T apply from environments folder
cd terraform-aws-infra/environments && terraform apply
```

### Always Do This ✅

```bash
# Apply per environment/region
cd terraform-aws-infra/environments/dev/ap-south-1 && terraform init && terraform plan
cd terraform-aws-infra/environments/stg/ap-south-1 && terraform init && terraform plan
cd terraform-aws-infra/environments/prod/ap-south-1 && terraform init && terraform plan
```

## Quick Start

### 1. Initialize Development Environment

```bash
cd terraform-aws-infra/environments/dev/ap-south-1
terraform init
```

### 2. Review Plan

```bash
terraform plan -var-file="terraform.tfvars"
```

### 3. Apply Configuration

```bash
terraform apply -var-file="terraform.tfvars"
```

### 4. Verify Outputs

```bash
terraform output
```

## Configuration

### terraform.tfvars

Environment-specific values. **NOT SENSITIVE** - safe to commit.

```hcl
project_name = "acme"
environment  = "dev"
vpc_cidr_block = "10.0.0.0/16"
enable_alb   = true
```

### Sensitive Values

**Never** in terraform.tfvars or Git:
- Passwords, API keys, private keys
- Account IDs in plain text
- AWS credentials

Use instead:
- AWS Secrets Manager
- SSM Parameter Store
- CI/CD secret stores (GitHub Secrets, GitLab CI vars)
- TF_VAR_* environment variables

### Variable Hierarchy (Lowest to Highest Precedence)

1. Module defaults (variables.tf default values)
2. Environment tfvars (terraform.tfvars)
3. Pipeline env vars (TF_VAR_* from CI/CD)
4. CLI -var flags (break-glass scenarios only)

## Supported Environments & Regions

### Environments

| Code | Purpose | Deletion Protection | State Versioning |
|------|---------|-------------------|------------------|
| dev | Development & testing | false | 7 days retention |
| stg | Staging / pre-prod | false | 30 days retention |
| prod | Production workloads | true | Permanent |

### Regions

| Short Code | Full Name | terraform.tfvars |
|----------|-----------|-----------------|
| aps1 | ap-south-1 (Mumbai) | enabled |
| use1 | us-east-1 (Virginia) | ready |
| euw1 | eu-west-1 (Ireland) | ready |

### Adding New Environment

1. Create folder: `environments/{env}/{region_short}/`
2. Copy files from `dev/ap-south-1/` template
3. Update terraform.tfvars for environment
4. Create S3 bucket & DynamoDB table for state
5. Configure backend in versions.tf
6. Run: `terraform init`

## Module Consumption

### Example: VPC Module

```hcl
# Relative path to module library
module "vpc" {
  source = "../../../terraform-aws-modules/modules/networking/vpc"

  name               = "${var.project_name}-${var.environment}-aps1-core-vpc"
  cidr_block         = var.vpc_cidr_block
  enable_nat_gateway = true

  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = data.aws_availability_zones.available.names

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
```

## Deployment Workflow

### Local Development

```bash
# 1. Initialize
cd environments/dev/ap-south-1
terraform init

# 2. Plan
terraform plan -var-file="terraform.tfvars" -out=tfplan

# 3. Review
cat tfplan

# 4. Apply
terraform apply tfplan

# 5. Output
terraform output
```

### CI/CD Pipeline (Recommended)

```bash
# Pre-deployment checks
terraform validate
terraform plan -var-file="terraform.tfvars" -lock=false

# Apply (protected by branch rules)
terraform apply -var-file="terraform.tfvars" -auto-approve

# Post-deployment verification
terraform output
```

## State Management

### State Files Location

```
s3://acme-tfstate-{env}-aps1/
  ├── terraform.tfstate          # Current state
  ├── terraform.tfstate.backup   # Previous state
  └── ... (versioned snapshots)
```

### State Access Control

✅ **Allowed:**
- CI/CD pipeline IAM role (deploy)
- Terraform admins (via pipeline only)

❌ **Not Allowed:**
- Direct S3 console access for humans
- Direct modification of state files
- State file pushes from local machines (except break-glass)

### State Cross-Environment Reads

```hcl
# Read outputs from another environment's state
data "terraform_remote_state" "prod_vpc" {
  backend = "s3"
  config = {
    bucket = "acme-tfstate-prod-aps1"
    key    = "terraform.tfstate"
    region = "ap-south-1"
  }
}

# Use prod VPC ID in dev resources (read-only)
resource "aws_security_group" "cross_env" {
  vpc_id = data.terraform_remote_state.prod_vpc.outputs.vpc_id
  # ...
}
```

## Naming Convention

All resources follow enterprise pattern:

```
{company}-{env}-{region_short}-{service}-{resource_type}-{index}
```

**Examples:**
- VPC: `acme-dev-aps1-core-vpc`
- ALB: `acme-stg-aps1-core-alb`
- Subnet: `acme-prod-aps1-core-subnet-pub-01`

## Branching Strategy

```
main (production)
  ├── staging (staging-ready)
  │   └── develop (integration)
  │       ├── feature/TICKET-123-add-nat
  │       ├── fix/TICKET-456-sg-rule
  │       └── hotfix/TICKET-789-incident
```

### Branch Protection Rules (prod)

- ✅ Minimum 2 approvals required
- ✅ Passing CI (validate + plan + security scan)
- ✅ Linear history (no merge commits)
- ✅ Restrict approvers to infra-team group

## Troubleshooting

### State Lock Issues

```bash
# List locks
aws dynamodb scan --table-name terraform-lock

# Force unlock (use with caution)
terraform force-unlock <LOCK_ID>
```

### Backend Configuration Issues

```bash
# Re-initialize backend
rm -rf .terraform
terraform init -reconfigure

# Verify state
terraform state list
terraform state show 'module.vpc.aws_vpc.this'
```

### Plan Failures

```bash
# Validate syntax
terraform validate

# Detailed plan
terraform plan -var-file="terraform.tfvars" -input=false

# Debug mode
TF_LOG=DEBUG terraform plan
```

## Prerequisites

- Terraform >= 1.7.0, < 2.0.0
- AWS CLI v2 configured with credentials
- Valid AWS account & IAM permissions
- S3 bucket & DynamoDB table for state (per environment)
- terraform-aws-modules repository in parent directory

## File Descriptions

### versions.tf
- Terraform version constraint (>= 1.7.0, < 2.0.0)
- AWS provider version constraint (~> 5.40)
- Backend configuration (S3 + DynamoDB)
- Default tags for all resources

### variables.tf
- Input variables with `description`, `type`, `default`
- Validation blocks for complex constraints
- No hardcoded values

### outputs.tf
- Output values for cross-environment consumption
- VPC IDs, ALB DNS names, subnet IDs, etc.
- Used by terraform_remote_state data source

### main.tf
- Module instantiation and resource definitions
- **Important:** No terraform init/apply from root!
- Execute only from `environments/{env}/{region}/`

### terraform.tfvars
- Per-environment variable values
- Safe to commit (no secrets)
- Loaded automatically by terraform apply

## Documentation

See `terraform-aws-modules/README.md` for module library documentation.

## Related Repositories

- **terraform-aws-modules** - Reusable module library
- Enterprise Terraform Strategy Review - Strategic documentation

## Support & Contact

For issues or questions:
1. Check module README in terraform-aws-modules
2. Review terraform.tfvars for configuration issues
3. Contact platform-team

---

**Last Updated:** 2026-04-20  
**Enterprise Standard:** Enterprise Terraform Strategy Review  
**Maintained By:** platform-team
