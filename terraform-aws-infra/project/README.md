# Single Project - Reusable Infrastructure Code

This folder contains a **single, reusable Terraform configuration** that deploys the **same infrastructure** to any environment, region, or project by changing **runtime parameters only**.

## 🎯 Key Principle

> **One infrastructure code. One project folder. Infinite reusability.**

Parameters passed at runtime determine:
- What project/company deploys it
- Which environment (dev, stg, prod)
- Which AWS region
- Network configuration (CIDR blocks)
- Feature toggles (ALB, NAT, VPN, etc.)

**The code itself never changes.**

---

## 📁 Folder Structure

```
project/
├── main.tf                      ← Infrastructure definitions (NEVER CHANGES)
├── variables.tf                 ← Parameterized inputs (NEVER CHANGES)
├── outputs.tf                   ← Output values (NEVER CHANGES)
├── versions.tf                  ← Provider config (NEVER CHANGES)
├── terraform.tfvars             ← Default parameters (can override with -var flag)
├── deploy.ps1                   ← PowerShell deployment automation
├── deploy.sh                    ← Bash deployment automation
└── README.md (this file)
```

**NO separate folders per environment.**  
**NO separate files per region.**  
**ALL configuration through runtime parameters.**

---

## 🚀 Quick Start

### Windows PowerShell

```powershell
cd project

# Deploy to dev with default parameters (ap-south-1, VPC 10.0.0.0/16)
.\deploy.ps1 -Action apply

# Deploy to production in different region
.\deploy.ps1 -Environment prod -Region us-east-1 -Action apply

# Deploy with custom network configuration
.\deploy.ps1 -Environment stg -VpcCidr 10.1.0.0/16 -Action apply

# Destroy infrastructure
.\deploy.ps1 -Environment dev -Action destroy
```

### Linux/Mac Bash

```bash
cd project

# Deploy to dev with defaults
./deploy.sh -a apply

# Deploy to production in different region
./deploy.sh -e prod -r us-east-1 -a apply

# Deploy with custom CIDR
./deploy.sh --environment stg --vpc-cidr 10.1.0.0/16 --action apply

# Get help
./deploy.sh --help
```

---

## 📋 Available Parameters

### Required at First Init
None! All have defaults.

### Common Parameters

```bash
# PowerShell syntax
.\deploy.ps1 -Environment dev -Region ap-south-1 -Project acme -VpcCidr 10.0.0.0/16 -Action apply

# Bash syntax
./deploy.sh -e dev -r ap-south-1 -p acme --vpc-cidr 10.0.0.0/16 -a apply
```

| Parameter | Default | Description | Example |
|-----------|---------|-------------|---------|
| `-Environment` / `-e` | `dev` | Environment name | `prod`, `stg`, `dr` |
| `-Region` / `-r` | `ap-south-1` | AWS region | `us-east-1`, `eu-west-1` |
| `-RegionCode` / `-c` | Auto | Region code | `aps1`, `use1`, `euw1` |
| `-VpcCidr` / `--vpc-cidr` | `10.0.0.0/16` | VPC CIDR block | `10.1.0.0/16`, `172.16.0.0/16` |
| `-Project` / `-p` | `acme` | Project/company name | `mycompany`, `client-xyz` |
| `-Action` / `-a` | `plan` | Action | `init`, `plan`, `apply`, `destroy` |
| `-BackendBucket` / `-b` | Auto-generated | S3 bucket name | Rarely needed |

---

## 💡 Common Deployment Scenarios

### Scenario 1: Deploy Dev Environment

```bash
# Windows
.\deploy.ps1 -Environment dev -Action init
.\deploy.ps1 -Environment dev -Action apply

# Linux
./deploy.sh -e dev -a init
./deploy.sh -e dev -a apply
```

Creates:
- S3 backend: `acme-tfstate-dev-aps1`
- Resources: `acme-dev-aps1-vpc`, `acme-dev-aps1-alb`, etc.

### Scenario 2: Deploy Production in Different Region

```bash
# Windows
.\deploy.ps1 -Environment prod -Region us-east-1 -Action apply

# Linux
./deploy.sh -e prod -r us-east-1 -a apply
```

Creates:
- S3 backend: `acme-tfstate-prod-use1`
- Resources: `acme-prod-use1-vpc`, `acme-prod-use1-alb`, etc.

### Scenario 3: Deploy for Different Company

```bash
# Windows
.\deploy.ps1 -Project techcorp -Environment prod -Action apply

# Linux
./deploy.sh -p techcorp -e prod -a apply
```

Creates:
- S3 backend: `techcorp-tfstate-prod-aps1`
- Resources: `techcorp-prod-aps1-vpc`, etc.

**SAME code deployed for a different company - just change the project name!**

### Scenario 4: Deploy Multiple Environments

```bash
# Initialize all three environments
./deploy.sh -e dev -a init
./deploy.sh -e stg -a init
./deploy.sh -e prod -a init

# Deploy all three
./deploy.sh -e dev -a apply
./deploy.sh -e stg -a apply
./deploy.sh -e prod -a apply
```

All use the **same infrastructure code**, just different parameters.

---

## 🔄 Workflow: Complete Deployment

### Step 1: Initialize (First Time Only)

```bash
# Initialize Terraform for dev environment
./deploy.sh -e dev -a init

# This creates:
# - Local .terraform directory
# - Connects to S3 backend (creates bucket automatically)
# - Sets up DynamoDB lock table
```

### Step 2: Plan Changes

```bash
# See what will be created
./deploy.sh -e dev -a plan

# Output shows:
# + aws_vpc.this (VPC)
# + aws_subnet.public (2 subnets)
# + aws_lb.this (ALB)
# + Security groups, route tables, etc.
```

### Step 3: Review & Apply

```bash
# Deploy to AWS
./deploy.sh -e dev -a apply

# Terraform will ask for confirmation, then create all resources
```

### Step 4: Verify

```bash
# Get output values
./deploy.sh -e dev -a output

# Shows:
# alb_dns_name = "acme-dev-aps1-alb-123.ap-south-1.elb.amazonaws.com"
# vpc_id = "vpc-xxxxx"
# etc.
```

---

## 📊 Parameter-Driven Naming

All resources are automatically named using your parameters:

```
Format: {project}-{environment}-{region_code}-{service}-{resource_type}

Examples:
project_name = "acme"
environment = "dev"
region = "ap-south-1"

Creates:
  VPC:           acme-dev-aps1-vpc
  ALB:           acme-dev-aps1-alb
  ALB SG:        acme-dev-aps1-alb-sg
  Public subnet: acme-dev-aps1-public-subnet
  Tags:          Project=acme, Environment=dev, Region=ap-south-1
```

---

## 🔐 Backend Configuration

Backend S3 bucket is auto-generated from parameters:

```
{project}-tfstate-{environment}-{region_code}

Examples:
acme-tfstate-dev-aps1      (dev environment)
acme-tfstate-prod-use1     (prod in us-east-1)
techcorp-tfstate-stg-euw1  (stagingfor different company)
```

**One-time S3 setup:**

```bash
# Run this once per region (S3 backend will be created automatically)
aws s3api create-bucket \
  --bucket acme-tfstate-dev-aps1 \
  --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1
```

---

## 🎛️ Adjusting Infrastructure per Deployment

Change infrastructure without editing code:

### Disable ALB
```bash
# Code doesn't change, just pass a variable
# (requires variables.tf modification if not present)
./deploy.sh -e dev -a apply  # ALB enabled (default)
```

### Use Different Network (CIDR)
```bash
# Dev with 10.0.0.0/16
./deploy.sh -e dev --vpc-cidr 10.0.0.0/16 -a apply

# Staging with 10.1.0.0/16
./deploy.sh -e stg --vpc-cidr 10.1.0.0/16 -a apply

# Production with 10.2.0.0/16
./deploy.sh -e prod --vpc-cidr 10.2.0.0/16 -a apply
```

### Different Regions
```bash
# Mumbai (ap-south-1)
./deploy.sh -r ap-south-1 -a apply

# Virginia (us-east-1)
./deploy.sh -r us-east-1 -a apply

# Ireland (eu-west-1)
./deploy.sh -r eu-west-1 -a apply
```

---

## 🏗️ What Gets Deployed

From single code, you get:

### Networking
- ✅ VPC with configurable CIDR
- ✅ 2 Public subnets with Internet Gateway
- ✅ 2 Private subnets with NAT Gateway
- ✅ Automatic route tables and routes
- ✅ Application Load Balancer (ALB)
- ✅ Security groups

### Features
- ✅ Multi-AZ deployment (automatic)
- ✅ Conditional ALB, NAT, VPN, Flow Logs
- ✅ Automatic tagging (project, env, region)
- ✅ CloudWatch logging ready
- ✅ S3 state backend with encryption
- ✅ DynamoDB state locking

---

## 🛠️ Adding More Infrastructure

To add modules (RDS, S3, etc.), just edit `main.tf`:

```hcl
# Add to main.tf
module "rds_database" {
  source = "../../terraform-aws-modules/modules/database/rds"
  
  identifier            = "${local.name_prefix}-postgres"
  engine                = "postgres"
  engine_version        = "14.7"
  instance_class        = "db.t3.micro"
  allocated_storage     = 20
  vpc_security_group_ids = [aws_security_group.rds.id]
}
```

Then redeploy - code change applies to all deployments:

```bash
./deploy.sh -e dev -a apply
./deploy.sh -e stg -a apply
./deploy.sh -e prod -a apply
```

---

## 🗑️ Cleanup

### Destroy Specific Environment

```bash
./deploy.ps1 -Environment dev -Action destroy
```

### Destroy All Environments

```bash
./deploy.sh -e dev -a destroy
./deploy.sh -e stg -a destroy
./deploy.sh -e prod -a destroy
```

---

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| **"Backend not configured"** | Run `./deploy.sh -a init` first |
| **"S3 bucket exists"** | State already migrated; normal operation |
| **"Invalid region"** | Use full region name: `us-east-1` not `use1` |
| **"CIDR overlap"** | Use different `--vpc-cidr` for each environment |

---

## 🎓 Best Practices

1. ✅ Always start with `init` on first deployment
2. ✅ Always review plan before apply
3. ✅ Use `-Environment` to separate deployments
4. ✅ Change `-VpcCidr` per environment to avoid overlaps
5. ✅ Keep `-Project` consistent within organization
6. ✅ Document any manual `-var` overrides

---

## 📞 Command Reference

### PowerShell Quick Reference

```powershell
# Initialize
.\deploy.ps1 -Environment dev -Action init

# Plan
.\deploy.ps1 -Environment dev -Action plan

# Deploy
.\deploy.ps1 -Environment dev -Action apply

# See outputs
.\deploy.ps1 -Environment dev -Action output

# Destroy
.\deploy.ps1 -Environment dev -Action destroy

# Help
Get-Help .\deploy.ps1 -Full
```

### Bash Quick Reference

```bash
# Initialize
./deploy.sh -e dev -a init

# Plan
./deploy.sh -e dev -a plan

# Deploy
./deploy.sh -e dev -a apply

# Outputs
./deploy.sh -e dev -a output

# Destroy
./deploy.sh -e dev -a destroy

# Help
./deploy.sh --help
```

---

## ✨ Summary

- ✅ **ONE infrastructure code** for all deployments
- ✅ **NO code duplication** (0% vs 67-98%)
- ✅ **Parameters control everything** (env, region, project, CIDR, etc.)
- ✅ **Reusable across projects** (change project name, same code works)
- ✅ **Easy to maintain** (fix code once, affects all)
- ✅ **Simple automation** (PowerShell/Bash scripts)
- ✅ **Scales infinitely** (add new deployment = new parameter combination)

---

## 🚀 Quick Start

### Step 1: Navigate to Project Directory
```bash
cd terraform-aws-infra/project
```

### Step 2: Initialize Terraform for Dev Environment
```bash
terraform init -backend-config=backend-dev-aps1.tfvars
```

### Step 3: Plan Infrastructure
```bash
terraform plan -var-file=../tfvars/dev-aps1.tfvars -out=dev-plan.tfplan
```

### Step 4: Deploy
```bash
terraform apply dev-plan.tfplan
```

---

## 📋 Available Environments

| Environment | Region | Short Code | File | Command |
|-------------|--------|------------|------|---------|
| Dev | ap-south-1 | aps1 | `dev-aps1.tfvars` | `terraform apply -var-file=../tfvars/dev-aps1.tfvars` |
| Staging | ap-south-1 | aps1 | `stg-aps1.tfvars` | `terraform apply -var-file=../tfvars/stg-aps1.tfvars` |
| Production | ap-south-1 | aps1 | `prod-aps1.tfvars` | `terraform apply -var-file=../tfvars/prod-aps1.tfvars` |
| Dev | us-east-1 | use1 | `dev-use1.tfvars` | `terraform apply -var-file=../tfvars/dev-use1.tfvars` |
| Staging | us-east-1 | use1 | `stg-use1.tfvars` | `terraform apply -var-file=../tfvars/stg-use1.tfvars` |
| Production | us-east-1 | use1 | `prod-use1.tfvars` | `terraform apply -var-file=../tfvars/prod-use1.tfvars` |
| Production | eu-west-1 | euw1 | `prod-euw1.tfvars` | `terraform apply -var-file=../tfvars/prod-euw1.tfvars` |

---

## 🔑 Key Parameters

### Required Variables (in .tfvars files)

```hcl
project_name     = "acme"              # Company/project name (≤10 chars)
environment      = "dev"               # dev, stg, prod, dr
aws_region       = "ap-south-1"        # Full AWS region name
region_short_code = "aps1"             # Short code (aps1, use1, euw1)
```

### Network Configuration

```hcl
vpc_cidr_block       = "10.0.0.0/16"           # VPC CIDR
public_subnet_cidrs  = ["10.0.1.0/24", ...]   # Public subnets
private_subnet_cidrs = ["10.0.10.0/24", ...]  # Private subnets
```

### Feature Flags

```hcl
enable_alb         = true              # Deploy ALB
alb_internal       = false             # false = internet-facing, true = internal
enable_nat_gateway = true              # Enable NAT for private subnets
enable_vpn_gateway = true              # Enable VPN (usually prod only)
enable_flow_logs   = false             # VPC Flow Logs (usually prod only)
```

---

## 📊 Naming Convention

All resources follow enterprise standard:

**Format:** `{project}-{environment}-{region_code}-{service}`

**Examples:**
- VPC: `acme-dev-aps1-vpc`
- ALB: `acme-prod-aps1-alb`
- Security Group: `acme-stg-use1-alb-sg`

---

## 💾 S3 Backend Setup

### One-Time Setup (per environment/region)

```powershell
# Create S3 bucket for Terraform state
aws s3api create-bucket `
  --bucket acme-tfstate-dev-aps1 `
  --region ap-south-1 `
  --create-bucket-configuration LocationConstraint=ap-south-1

# Enable versioning
aws s3api put-bucket-versioning `
  --bucket acme-tfstate-dev-aps1 `
  --versioning-configuration Status=Enabled

# Block public access
aws s3api put-public-access-block `
  --bucket acme-tfstate-dev-aps1 `
  --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

# Create DynamoDB lock table (one-time for all environments)
aws dynamodb create-table `
  --table-name terraform-lock `
  --attribute-definitions AttributeName=LockID,AttributeType=S `
  --key-schema AttributeName=LockID,KeyType=HASH `
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 `
  --region ap-south-1
```

---

## 🔄 Workflow Examples

### Deploy to New Environment

```bash
# 1. Create new .tfvars file (e.g., dev-apne1.tfvars)
# 2. Create backend config (e.g., backend-dev-apne1.tfvars)
# 3. Init
terraform init -backend-config=backend-dev-apne1.tfvars
# 4. Plan & Apply
terraform plan -var-file=../tfvars/dev-apne1.tfvars
terraform apply -var-file=../tfvars/dev-apne1.tfvars
```

### Switch Between Environments

```bash
# From dev to prod (same region)
terraform plan -var-file=../tfvars/prod-aps1.tfvars

# From ap-south-1 to us-east-1
terraform plan -var-file=../tfvars/dev-use1.tfvars
```

### Destroy Specific Environment

```bash
terraform destroy -var-file=../tfvars/dev-aps1.tfvars
```

---

## 📈 Extending the Project

### Add RDS Database

Edit `main.tf` and add:

```hcl
module "rds_postgres" {
  source = "../../terraform-aws-modules/modules/database/rds"

  identifier            = "${local.name_prefix}-postgres"
  engine                = "postgres"
  engine_version        = "14.7"
  instance_class        = "db.t3.micro"
  allocated_storage     = 20
  storage_encrypted     = true
  
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  tags = merge(var.common_tags, { Name = "${local.name_prefix}-postgres" })
}
```

Then deploy:
```bash
terraform plan -var-file=../tfvars/dev-aps1.tfvars
terraform apply -var-file=../tfvars/dev-aps1.tfvars
```

### Add S3 Bucket

```hcl
module "s3_data" {
  source = "../../terraform-aws-modules/modules/storage/s3"

  bucket_name          = "${local.name_prefix}-data"
  enable_versioning    = true
  enable_encryption    = true
  block_public_access  = true

  tags = merge(var.common_tags, { Name = "${local.name_prefix}-data" })
}
```

---

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| **"Backend already exists"** | State already migrated; just run plan/apply with correct var-file |
| **"Region not found"** | Update `region_code_map` in variables.tf for new regions |
| **"Subnet overlap"** | Ensure CIDR ranges don't conflict in tfvars files |
| **"S3 bucket exists"** | Terraform state was created; check backend S3 bucket |

---

## 🎓 Best Practices

1. **Always use var-file**: `terraform plan -var-file=../tfvars/ENV-REGION.tfvars`
2. **Review plan before apply**: Never apply without reviewing changes
3. **Keep tfvars in git**: Commit environment configs (no secrets!)
4. **Use consistent tags**: All resources get project/env/region tags
5. **Document CIDR ranges**: Keep separate IP ranges per environment
6. **Lock DynamoDB table**: Prevents concurrent Terraform runs

---

## 📞 Support

For questions about:
- **Module usage**: See `terraform-aws-modules/README.md`
- **Variable inputs**: Run `terraform variables`
- **Output values**: Run `terraform output`

