# Standard COE Terraform Workflow Guide

This guide explains the **standard enterprise Terraform approach** used in this COE (Center of Excellence).

## 🎯 Core Principle

**One infrastructure code. Multiple .tfvars files. Infinite reusability.**

```
terraform-aws-modules/            ← Central module library (shared by all)
    ↓
terraform-aws-infra/project/       ← Reference/template infrastructure
    ├─ main.tf                     ← Single reusable code
    ├─ variables.tf               ← Parameter definitions
    ├─ dev.tfvars                 ← Dev parameters
    ├─ prod.tfvars                ← Prod parameters
    └─ ...
    ↓
Team-A/                           ← Team A project (uses same main.tf)
    ├─ main.tf                    ← Same as reference
    ├─ dev.tfvars                 ← Team A dev params
    └─ prod.tfvars                ← Team A prod params
    ↓
Team-B/                           ← Team B project (uses same main.tf)
    ├─ main.tf                    ← Same as reference
    ├─ dev.tfvars                 ← Team B dev params
    └─ prod.tfvars                ← Team B prod params
```

---

## 📊 Architecture Diagram

```
┌─────────────────────────────────────────────────┐
│  terraform-aws-modules/ (Central Library)       │
├─────────────────────────────────────────────────┤
│  • networking/vpc/                              │
│  • networking/alb/                              │
│  • storage/s3/                                  │
│  • compute/airflow/                             │
│  • database/rds/                                │
│  • ... (all shared modules)                     │
└────────────────┬────────────────────────────────┘
                 │ (Referenced by)
                 ├─────────────────┬──────────────┬────────────┐
                 ↓                 ↓              ↓            ↓
        ┌────────────────┐  ┌────────────┐  ┌────────────┐  ┌──────────────┐
        │ Reference      │  │ Team-A     │  │ Team-B     │  │ Team-C       │
        │ Project        │  │ Project    │  │ Project    │  │ Project      │
        ├────────────────┤  ├────────────┤  ├────────────┤  ├──────────────┤
        │ main.tf        │  │ main.tf    │  │ main.tf    │  │ main.tf      │
        │ dev.tfvars     │  │ dev.tfvars │  │ dev.tfvars │  │ dev.tfvars   │
        │ prod.tfvars    │  │ prod.tfvars│  │ prod.tfvars│  │ prod.tfvars  │
        └────────────────┘  └────────────┘  └────────────┘  └──────────────┘
```

**All projects reference the same central modules.**

---

## 📋 Workflow Steps

### Step 1: Initialize

```bash
cd terraform-aws-infra/project/
terraform init
```

Terraform downloads modules from central library.

### Step 2: Plan

```bash
# Plan for development
terraform plan -var-file="dev.tfvars"

# Shows what will be created/modified/destroyed
```

### Step 3: Apply

```bash
# Apply configuration
terraform apply -var-file="dev.tfvars"

# Resources created based on main.tf + dev.tfvars
```

### Step 4: Verify

```bash
# Get outputs
terraform output

# Shows deployed resource details (IPs, IDs, etc)
```

---

## 📁 File Responsibilities

### main.tf (Infrastructure Code)
**Responsibility:** Define infrastructure

```hcl
# ONE file that never changes
# Contains all resource definitions

module "vpc" {
  source = "../../terraform-aws-modules/modules/networking/vpc"
  # Uses variables from .tfvars file
  vpc_cidr_block = var.vpc_cidr_block
}

module "alb" {
  source = "../../terraform-aws-modules/modules/networking/alb"
  # Uses variables from .tfvars file
  name = "${var.project_name}-${var.environment}-alb"
}
```

**Owner:** Infrastructure/Platform team  
**Change Frequency:** Rarely (when adding new resources)  
**Shared?** Yes (all teams use same)  

### variables.tf (Parameter Definitions)
**Responsibility:** Define what parameters exist

```hcl
# Lists ALL available parameters
# Defines defaults and validation

variable "project_name" {
  type = string
  description = "Project name"
}

variable "vpc_cidr_block" {
  type = string
  validation {
    condition = can(cidrhost(var.vpc_cidr_block, 0))
  }
}
```

**Owner:** Infrastructure/Platform team  
**Change Frequency:** When adding new parameters  
**Shared?** Yes (all teams use same)  

### .tfvars Files (Parameter Values)
**Responsibility:** Provide actual parameter values

```hcl
# Sets parameter VALUES for specific deployment
# Different file per environment/project

# dev.tfvars
project_name = "acme"
environment = "dev"
vpc_cidr_block = "10.0.0.0/16"

# prod.tfvars
project_name = "acme"
environment = "prod"
vpc_cidr_block = "10.2.0.0/16"
```

**Owner:** Each team/project  
**Change Frequency:** Often (adding environments, scaling)  
**Shared?** No (each team has own)  

---

## 🔄 Deployment Scenarios

### Scenario 1: Deploy Development

```bash
cd terraform-aws-infra/project/
terraform apply -var-file="dev.tfvars"

# Resources created:
# - acme-dev-aps1-vpc
# - acme-dev-aps1-alb
# - Security groups, subnets, etc.
```

### Scenario 2: Deploy Production in Different Region

```bash
cd terraform-aws-infra/project/
terraform apply -var-file="prod-use1.tfvars"

# Resources created:
# - acme-prod-use1-vpc
# - acme-prod-use1-alb
# - In us-east-1 region (from prod-use1.tfvars)
```

### Scenario 3: Deploy for Different Company

```bash
# Create team-specific .tfvars
cp prod.tfvars client-techcorp-prod.tfvars

# Edit client-techcorp-prod.tfvars
project_name = "techcorp"
vpc_cidr_block = "172.16.0.0/16"

# Deploy
cd terraform-aws-infra/project/
terraform apply -var-file="client-techcorp-prod.tfvars"

# Resources created:
# - techcorp-prod-aps1-vpc
# - techcorp-prod-aps1-alb
```

### Scenario 4: Team-A Deploys Their Own Infrastructure

```bash
cd team-a/
terraform init
terraform apply -var-file="prod.tfvars"

# Resources created:
# - team-a-prod-aps1-vpc (from their prod.tfvars)
# - team-a-prod-aps1-alb
# Uses same main.tf and modules from central library
```

---

## 🎯 Key Concepts

### 1. No Code Duplication

```
❌ Old approach (bad):
dev/main.tf (copy 1)
stg/main.tf (copy 2)
prod/main.tf (copy 3)
→ 3 copies to maintain

✅ New approach (good):
main.tf (single file)
dev.tfvars
stg.tfvars
prod.tfvars
→ 1 file + 3 parameter files
```

### 2. Modules are Centralized

```
❌ Bad: Each team copies modules
team-a/modules/vpc/
team-b/modules/vpc/
→ 2 copies, conflicts on update

✅ Good: Central module library
terraform-aws-modules/modules/vpc/
All teams reference it
→ 1 source of truth
```

### 3. Parameters Control Everything

```
Same main.tf produces different infrastructure:

prod.tfvars:
  project_name = "acme"
  vpc_cidr = "10.2.0.0/16"
  region = "ap-south-1"
  → Creates: acme-prod-aps1-vpc

prod-use1.tfvars:
  project_name = "acme"
  vpc_cidr = "10.20.0.0/16"
  region = "us-east-1"
  → Creates: acme-prod-use1-vpc

No code change. Parameters only.
```

---

## 📊 .tfvars File Structure

### Required Variables

Every `.tfvars` file must have:

```hcl
project_name      = "your-project"      # Your company/project
environment       = "dev"                # dev/stg/prod/dr
aws_region        = "ap-south-1"        # AWS region
vpc_cidr_block    = "10.0.0.0/16"       # VPC CIDR
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
```

### Optional Variables

```hcl
enable_alb        = true                # Create ALB?
enable_nat_gateway = true               # Create NAT?
enable_flow_logs = false                # Enable VPC Flow Logs?
acm_certificate_arn = ""                # HTTPS certificate
```

### Tags

```hcl
common_tags = {
  Environment = "production"
  Project = "acme"
  Owner = "Infrastructure-Team"
  CostCenter = "Engineering"
}
```

---

## 🚀 CI/CD Integration

### GitHub Actions Example

```yaml
name: Deploy Infrastructure

on: [workflow_dispatch]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v2
      - run: |
          cd terraform-aws-infra/project
          terraform init
          terraform plan -var-file="prod.tfvars"
          terraform apply -var-file="prod.tfvars"
```

**Key:** Same approach works for all CI/CD platforms.

---

## ✅ Best Practices

### DO ✅

```
✅ Use .tfvars files for parameters
✅ Keep main.tf generic and reusable
✅ Reference central modules
✅ Version control all .tfvars files
✅ Use consistent naming conventions
✅ Tag all resources
✅ Review terraform plan before apply
✅ Keep modules small and focused
```

### DON'T ❌

```
❌ Put hardcoded values in main.tf
❌ Copy modules into project folders
❌ Create separate main.tf per environment
❌ Use different variable names per team
❌ Commit tfstate files to git
❌ Store secrets in .tfvars (use AWS Secrets Manager)
❌ Skip terraform plan
❌ Create monolithic modules
```

---

## 🔐 Security Practices

### State File Protection

```hcl
# versions.tf
terraform {
  backend "s3" {
    bucket = "acme-tfstate-prod-aps1"
    key = "terraform.tfstate"
    encrypt = true
    dynamodb_table = "terraform-lock"
  }
}
```

### Secrets Management

```
❌ Don't put in .tfvars:
database_password = "secret123"

✅ Use AWS Secrets Manager:
database_password = data.aws_secretsmanager_secret_version.db_password.secret_string
```

---

## 🎓 Learning Path

1. **Read** this guide (you are here)
2. **Review** terraform-aws-infra/project/README.md
3. **Study** main.tf structure
4. **Examine** dev.tfvars vs prod.tfvars differences
5. **Run** terraform plan locally
6. **Deploy** to dev environment
7. **Review** outputs
8. **Create** your own .tfvars file
9. **Deploy** for your team

---

## 📞 Support

### Common Questions

**Q: Can I modify main.tf for my team?**  
A: No. main.tf should be identical for all teams. Use .tfvars for customization.

**Q: How do I add a new module?**  
A: Update main.tf (and everyone gets it). Create new .tfvars if needed.

**Q: My team needs different resources.**  
A: Use .tfvars to customize. If not possible, add feature flag to main.tf.

**Q: How do I update central modules?**  
A: Update terraform-aws-modules/. All teams get changes on next terraform init.

**Q: Can teams have separate state?**  
A: Yes! Each team has separate S3 bucket based on project/environment/region.

---

## 📚 Resources

| Document | Purpose |
|----------|---------|
| `project/README.md` | How to use terraform |
| `TEAM_PROJECT_TEMPLATE.md` | Template for team projects |
| `terraform-aws-modules/` | Central module library |
| `CI-CD/CI-CD_INTEGRATION_GUIDE.md` | CI/CD deployment |

---

## 🎉 Summary

**Standard COE Approach:**
1. ✅ Central module library (terraform-aws-modules/)
2. ✅ Reference infrastructure (terraform-aws-infra/project/)
3. ✅ Team projects (copy main.tf, create .tfvars)
4. ✅ Deploy: `terraform apply -var-file="env.tfvars"`
5. ✅ No code duplication
6. ✅ Parameters control everything
7. ✅ Scalable, maintainable, enterprise-grade

**This is the industry standard.** 🚀
