# Truly Reusable Infrastructure Architecture

## The Problem with Previous Approaches

**Old approach (separate tfvars files):**
```
tfvars/
├── dev-aps1.tfvars
├── stg-aps1.tfvars
├── prod-aps1.tfvars
└── prod-use1.tfvars
```

❌ Still creates multiple files  
❌ Still suggests "different infrastructure per environment"  
❌ Not truly DRY if you need to update file names  
❌ Confusing for teams - "why are there 4 files?"

---

## New Truly Reusable Approach

**Single infrastructure code with runtime parameters:**

```
project/
├── main.tf                    ← ONE file, used for EVERYTHING
├── variables.tf
├── outputs.tf
├── versions.tf
├── terraform.tfvars           ← Default values only
├── deploy.ps1
└── deploy.sh
```

✅ **ONE code base** - literally one main.tf  
✅ **Runtime parameters** - pass environment/region at command time  
✅ **Zero files per deployment** - all combinations use same files  
✅ **Truly reusable** - works for any project/environment/region  

---

## 💡 The Key Insight

> **Infrastructure is infrastructure. It doesn't change based on environment.**
> 
> Only **operational parameters** change (VPC CIDR, tags, feature flags, etc.)

Example:
- The code to create a VPC is the same everywhere
- The code to create subnets is the same everywhere
- The code to create ALB is the same everywhere
- What changes: CIDR blocks, names, tags, feature toggles

**Solution: Pass parameters at runtime, not as separate files**

---

## 🚀 How It Works

### Single Command, Infinite Variations

```bash
# Deploy dev in Mumbai
./deploy.sh -e dev -r ap-south-1 -a apply

# Deploy prod in Virginia  
./deploy.sh -e prod -r us-east-1 -a apply

# Deploy for different company
./deploy.sh -p techcorp -e dev -a apply

# Deploy with custom CIDR
./deploy.sh --vpc-cidr 10.1.0.0/16 -a apply
```

All use the **exact same main.tf**.

### What Parameters Do

```
CLI Parameters → terraform -var flags → main.tf variables → Resource creation
```

Example:
```bash
./deploy.sh -e prod -r us-east-1 -a apply

Translates to:
terraform apply \
  -var="project_name=acme" \
  -var="environment=prod" \
  -var="aws_region=us-east-1" \
  -var="region_short_code=use1" \
  -var="vpc_cidr_block=10.0.0.0/16"
```

The main.tf uses these variables to create resources with consistent naming:
```hcl
locals {
  name_prefix = "${var.project_name}-${var.environment}-${local.region_code}"
  # Result: "acme-prod-use1"
}

resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr_block
  tags = { Name = "${local.name_prefix}-vpc" }
  # Creates: acme-prod-use1-vpc
}
```

---

## 📊 Comparison: All Approaches

### ❌ Environment Folders (Old)
```
environments/dev/aps1/main.tf  ← Copy #1
environments/stg/aps1/main.tf  ← Copy #2
environments/prod/aps1/main.tf ← Copy #3

Files: 15+
Duplication: 67-98%
Reusability: Limited
Complexity: High
```

### ⚠️ Separate tfvars Files (Previous)
```
project/main.tf
tfvars/dev-aps1.tfvars  ← Parameter file #1
tfvars/stg-aps1.tfvars  ← Parameter file #2
tfvars/prod-aps1.tfvars ← Parameter file #3

Files: 7+
Duplication: 0% (code)
Reusability: Moderate
Complexity: Medium
Still suggests "different code per environment"
```

### ✅ Runtime Parameters (NOW)
```
project/main.tf                    ← ONE file
project/terraform.tfvars           ← Defaults only
deploy.ps1 / deploy.sh             ← Parameter handlers

./deploy.sh -e dev -a apply
./deploy.sh -e prod -r use1 -a apply
./deploy.sh -p techcorp -e dev -a apply

Files: 4
Duplication: 0%
Reusability: Perfect
Complexity: Minimal
Clearly shows: "Same infrastructure, different parameters"
```

---

## 🎯 Real-World Scenarios

### Scenario 1: Deploy to Multiple Regions

```bash
# Code doesn't change, parameters do
./deploy.sh -e prod -r ap-south-1 -a apply   # Mumbai
./deploy.sh -e prod -r us-east-1 -a apply    # Virginia
./deploy.sh -e prod -r eu-west-1 -a apply    # Ireland

# All three use the EXACT SAME main.tf
# Only S3 backend bucket differs (auto-generated from parameters)
```

### Scenario 2: Deploy for Different Clients

```bash
# Client 1
./deploy.sh -p acme -e prod -a apply
# Creates: acme-prod-aps1-vpc, acme-prod-aps1-alb, etc.

# Client 2 (same code!)
./deploy.sh -p techcorp -e prod -a apply
# Creates: techcorp-prod-aps1-vpc, techcorp-prod-aps1-alb, etc.

# Only parameter changed (project name)
# Infrastructure code identical
```

### Scenario 3: Deploy to 3 Environments

```bash
# All use same code
./deploy.sh -e dev -a apply     # Dev infrastructure
./deploy.sh -e stg -a apply     # Staging infrastructure
./deploy.sh -e prod -a apply    # Production infrastructure

# Parameters differ:
# - Different S3 buckets (dev/stg/prod in name)
# - Different resource names (dev/stg/prod in name)
# - Different tags (Environment=dev/stg/prod)
# Code remains identical
```

### Scenario 4: Deploy with Custom Network

```bash
# Different CIDR per environment (no code changes)
./deploy.sh -e dev --vpc-cidr 10.0.0.0/16 -a apply
./deploy.sh -e stg --vpc-cidr 10.1.0.0/16 -a apply
./deploy.sh -e prod --vpc-cidr 10.2.0.0/16 -a apply

# All three use the same main.tf
# Only CIDR parameter changes
```

---

## 🔄 Workflow: True Reusability

### Step 1: Write Infrastructure Code Once
```hcl
# main.tf - written once, used forever
resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr_block  # Parameter-driven
  tags = {
    Name = "${local.name_prefix}-vpc"  # Auto-named from parameters
  }
}
```

### Step 2: Deploy to Any Combination
```bash
# Development Mumbai
./deploy.sh -e dev -r ap-south-1 -a apply

# Development Virginia
./deploy.sh -e dev -r us-east-1 -a apply

# Production Mumbai
./deploy.sh -e prod -r ap-south-1 -a apply

# Production Virginia
./deploy.sh -e prod -r us-east-1 -a apply

# Different company
./deploy.sh -p different_company -e prod -a apply
```

All use **same main.tf**, **same variables.tf**, **same code**.

### Step 3: Maintain Once, Deploy Everywhere
```bash
# Fix a bug or improve networking setup
# Edit main.tf once

# Redeploy everywhere - fix automatically applies
./deploy.sh -e dev -r ap-south-1 -a apply
./deploy.sh -e dev -r us-east-1 -a apply
./deploy.sh -e prod -r ap-south-1 -a apply
./deploy.sh -e prod -r us-east-1 -a apply
./deploy.sh -p different_company -e prod -a apply
```

One fix, infinite benefit.

---

## 🎓 Benefits Explained

### For Operators
```
Before: Need to maintain 10+ separate Terraform files
After:  One set of files handles everything

Before: "Which file was prod again?"
After:  "./deploy.sh -e prod"

Before: Adding new region = 3-5 new files
After:  Adding new region = 1 command with -r flag
```

### For Organizations
```
Before: New client = new folder structure
After:  New client = change -p (project) parameter

Before: Drift between environments (different files)
After:  Perfect consistency (same code)

Before: Training: "Here's 6 modules to learn"
After:  Training: "3 parameters + 1 command"
```

### For Automation/CI-CD
```
Before: Deploy script needed to select which tfvars file
After:  Deploy script passes parameters directly

before: matrix:
  environment: [dev, stg, prod]
  region: [aps1, use1, euw1]
  Result: 9 separate CI/CD jobs

After: One generic deployment job, parameters control everything
```

---

## 📝 Parameter Examples

### Development Environment
```bash
./deploy.ps1 `
  -Environment dev `
  -Region ap-south-1 `
  -VpcCidr 10.0.0.0/16 `
  -Action apply
```

### Production Environment
```bash
./deploy.ps1 `
  -Environment prod `
  -Region us-east-1 `
  -VpcCidr 10.2.0.0/16 `
  -Action apply
```

### Different Company
```bash
./deploy.ps1 `
  -Project techcorp `
  -Environment prod `
  -Region eu-west-1 `
  -Action apply
```

---

## ✨ The Magic

With **zero changes to main.tf**, you can:

```
✅ Deploy to any AWS region
✅ Deploy to any environment (dev/stg/prod)
✅ Deploy for any project/company
✅ Use different network configurations
✅ Add/remove features conditionally
✅ Customize via 5-6 simple parameters
```

**Same code. Infinite deployments.**

---

## 🚀 Getting Started

```bash
# Initialize (one-time per environment/region combination)
./deploy.sh -e dev -a init

# Plan
./deploy.sh -e dev -a plan

# Deploy
./deploy.sh -e dev -a apply

# Change environment - same code!
./deploy.sh -e prod -r us-east-1 -a apply

# Change company - same code!
./deploy.sh -p newclient -e prod -a apply
```

---

## 🎯 Summary

| Aspect | Benefit |
|--------|---------|
| **One Code Base** | Maintain once, deploy everywhere |
| **Runtime Parameters** | Change env/region without editing files |
| **Zero Duplication** | True DRY principle |
| **Infinite Reusability** | Works for any client/project |
| **Consistent Infrastructure** | Same code = same quality |
| **Simple Automation** | Easy CI/CD integration |
| **Easy to Understand** | Parameters control everything |

---

## The Bottom Line

> **Don't maintain different infrastructure code for different environments.**  
> **Maintain ONE infrastructure code with PARAMETERS for different deployments.**

This is enterprise-grade, production-ready, truly reusable infrastructure-as-code.

