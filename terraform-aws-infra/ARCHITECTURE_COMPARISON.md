# Architecture Comparison: Old vs. New

## 🔴 Old Approach: Environment-Specific Folders

```
terraform-aws-infra/environments/
├── dev/ap-south-1/
│   ├── main.tf          ← Duplicated code
│   ├── variables.tf     ← Duplicated variables
│   ├── outputs.tf
│   ├── versions.tf
│   └── terraform.tfvars
│
├── stg/ap-south-1/
│   ├── main.tf          ← Same code copy-pasted
│   ├── variables.tf
│   ├── outputs.tf
│   ├── versions.tf
│   └── terraform.tfvars
│
└── prod/ap-south-1/
    ├── main.tf          ← Another copy
    ├── variables.tf
    ├── outputs.tf
    ├── versions.tf
    └── terraform.tfvars
```

### ❌ Drawbacks of Old Approach

| Problem | Impact |
|---------|--------|
| **Code Duplication** | Same code repeated 3+ times per region |
| **Maintenance Burden** | Fix one module → fix in 10+ folders |
| **Bug Propagation** | Mistakes replicated across environments |
| **State Confusion** | Easy to forget which folder is which |
| **Poor Scaling** | Adding new region = add 3+ new folders |
| **Limited Reusability** | Code tied to specific environment |
| **Hard to Audit** | Differences between environments unclear |

### 📊 Old Approach Complexity

```
Environments: 3 (dev, stg, prod)
Regions: 1 (ap-south-1)
Total Folders: 3

If adding 2 more regions:
→ Need 9 folders total
→ 9 copies of main.tf
→ 9 copies of variables.tf
→ Maintenance nightmare!
```

---

## 🟢 New Approach: Single Parameterized Project

```
terraform-aws-infra/
├── project/                         ← Single project, reusable code
│   ├── main.tf                      ← ONE copy, used for all deployments
│   ├── variables.tf                 ← Fully parameterized
│   ├── outputs.tf                   ← Dynamic naming
│   ├── versions.tf
│   ├── backend-*.tfvars             ← Backend configs
│   ├── deploy.ps1                   ← PowerShell automation script
│   └── deploy.sh                    ← Bash automation script
│
└── tfvars/                          ← Environment variables only
    ├── dev-aps1.tfvars              ← Just parameters, 20 lines
    ├── stg-aps1.tfvars
    ├── prod-aps1.tfvars
    ├── dev-use1.tfvars
    ├── stg-use1.tfvars
    ├── prod-use1.tfvars
    └── prod-euw1.tfvars
```

### ✅ Advantages of New Approach

| Benefit | Impact |
|---------|--------|
| **Single Source of Truth** | One main.tf for all environments |
| **Easy Maintenance** | Update code once, affects all deployments |
| **Consistent Infrastructure** | All environments use same templates |
| **Better Scaling** | Add new environment = add 1 .tfvars file |
| **Reusable Across Projects** | Use same code for different companies |
| **Runtime Parameterization** | Environment/region passed at deploy time |
| **Clear Audit Trail** | All differences in tfvars files |
| **DRY Principle** | Don't Repeat Yourself |

### 📊 New Approach Simplicity

```
Environments: 3 (dev, stg, prod)
Regions: 7 (aps1, use1, usw2, euw1, euc1, apse1, apne1)
Total Folders: 1 (project/)
Total tfvars files: 19

Code files: 4 (main.tf, variables.tf, outputs.tf, versions.tf)
Parameters files: 19 (.tfvars)

Scaling new region:
→ Add 3 tfvars files (dev, stg, prod)
→ Add 3 backend configs
→ No code changes needed!
```

---

## 📋 Deployment Command Comparison

### Old Approach

```bash
# Had to navigate to specific folder
cd terraform-aws-infra/environments/dev/ap-south-1/
terraform init
terraform plan
terraform apply

# To deploy to staging, had to navigate to different folder
cd ../../../stg/ap-south-1/
terraform init
terraform plan
terraform apply

# To deploy to prod in different region - had to create new folder structure!
cd /path/to/new/prod/use1/
# Copy all files, edit terraform.tfvars, terraform init, terraform plan...
```

### New Approach ✨

```powershell
# Windows PowerShell - one command for everything!
.\deploy.ps1 -Environment dev -Region aps1 -Action plan
.\deploy.ps1 -Environment dev -Region aps1 -Action apply

# Change to staging
.\deploy.ps1 -Environment stg -Region aps1 -Action apply

# Deploy to different region
.\deploy.ps1 -Environment prod -Region use1 -Action apply

# Deploy to EU (new region)
.\deploy.ps1 -Environment prod -Region euw1 -Action apply
```

```bash
# Bash/Linux - equally simple!
./deploy.sh dev aps1 plan
./deploy.sh dev aps1 apply

./deploy.sh stg aps1 apply
./deploy.sh prod use1 apply
./deploy.sh prod euw1 apply
```

---

## 🗂️ File Count & Duplication

### Old Approach (3 environments × 1 region)

```
Files Created:
├── dev/ap-south-1/       → 5 files (main.tf, vars, outputs, versions, tfvars)
├── stg/ap-south-1/       → 5 files (DUPLICATED)
└── prod/ap-south-1/      → 5 files (DUPLICATED)

Total: 15 files
Actual unique content: ~5 files
Duplication: 67%

If scaling to 7 regions × 3 environments:
→ 105 files
→ 98% duplication!
```

### New Approach (3 environments × 7 regions)

```
Files Created:
├── project/
│   ├── main.tf          (1 file)
│   ├── variables.tf     (1 file)
│   ├── outputs.tf       (1 file)
│   ├── versions.tf      (1 file)
│   ├── backend-*.tfvars (6 backend configs)
│   └── deploy.ps1, deploy.sh (scripts)
│
├── tfvars/
│   └── *.tfvars         (19 environment files)

Total: ~35 files
Actual unique code: 4 files
Parameter variation: 19 files
Duplication: 0%
```

---

## 🚀 Reusability for Multiple Projects

### Old Approach
❌ Code is tightly coupled to first project
❌ Cannot reuse for different company/project without major refactoring
❌ Different projects need different folder structures

### New Approach ✨

```powershell
# Project 1: Acme Corporation
.\deploy.ps1 -Environment dev -Region aps1 -Action apply

# Project 2: TechCorp (using SAME CODE)
# Just update tfvars with new company name
.\deploy.ps1 -Environment dev -Region aps1 -Action apply
# (tfvars file has: project_name = "techcorp")

# Project 3: StartupXYZ (using SAME CODE)
.\deploy.ps1 -Environment dev -Region aps1 -Action apply
# (tfvars file has: project_name = "startupxyz")
```

**Same infrastructure code deployed for 3 different projects!**

---

## 💡 Key Design Decisions

### 1. Dynamic Naming Convention

**Old:** Hardcoded per environment
```hcl
# dev/ap-south-1/terraform.tfvars
name = "acme-dev-vpc"  # Hardcoded

# stg/ap-south-1/terraform.tfvars
name = "acme-stg-vpc"  # Similar naming
```

**New:** Generated from parameters
```hcl
# tfvars/dev-aps1.tfvars
project_name = "acme"
environment = "dev"
region_short_code = "aps1"

# main.tf - generates automatically
locals {
  name_prefix = "${var.project_name}-${var.environment}-${local.region_code}"
  # Result: "acme-dev-aps1"
}
```

### 2. Backend Configuration

**Old:** Hardcoded S3 bucket per environment
```hcl
# dev/ap-south-1/versions.tf
backend "s3" {
  bucket = "acme-tfstate-dev-aps1"  # Must edit for each env
}

# stg/ap-south-1/versions.tf
backend "s3" {
  bucket = "acme-tfstate-stg-aps1"  # Must edit for each env
}
```

**New:** Dynamic backend configs
```bash
# backend-dev-aps1.tfvars
bucket = "acme-tfstate-dev-aps1"

# Deployed with:
terraform init -backend-config=backend-dev-aps1.tfvars
```

### 3. CIDR Management

**Old:** Manual assignment per folder
```
dev:  10.0.0.0/16
stg:  10.1.0.0/16 (had to remember)
prod: 10.2.0.0/16 (prone to errors)
```

**New:** Mapped and managed
```hcl
variable "cidr_map" {
  type = map(object({
    vpc_cidr = string
    public_subnets = list(string)
    private_subnets = list(string)
  }))
  default = {
    dev = { vpc_cidr = "10.0.0.0/16", ... }
    stg = { vpc_cidr = "10.1.0.0/16", ... }
    prod = { vpc_cidr = "10.2.0.0/16", ... }
  }
}
```

---

## 📈 Scaling Scenarios

### Scenario 1: Add New Region

**Old Approach:**
1. Create folders: environments/dev/eu-west-1/, environments/stg/eu-west-1/, environments/prod/eu-west-1/
2. Copy 5 files to each folder (15 files)
3. Edit terraform.tfvars for each environment
4. Update CIDR mappings
5. Test each environment separately
= **~30 minutes, 15 files added**

**New Approach:**
1. Create 3 tfvars files: dev-euw1.tfvars, stg-euw1.tfvars, prod-euw1.tfvars
2. Create 3 backend configs: backend-dev-euw1.tfvars, backend-stg-euw1.tfvars, backend-prod-euw1.tfvars
3. Run: `./deploy.sh dev euw1 apply`
= **~10 minutes, 6 files added, zero code changes**

### Scenario 2: Modify Infrastructure (all environments)

**Old Approach:**
1. Edit environments/dev/ap-south-1/main.tf
2. Edit environments/stg/ap-south-1/main.tf (apply same changes)
3. Edit environments/prod/ap-south-1/main.tf (apply same changes)
4. Test each environment
= **Risk of inconsistencies, ~30 minutes**

**New Approach:**
1. Edit project/main.tf once
2. Test with: `./deploy.sh dev aps1 plan`
3. Deploy to all environments: `./deploy.sh dev aps1 apply`, `./deploy.sh stg aps1 apply`, `./deploy.sh prod aps1 apply`
= **Consistent code, ~10 minutes**

---

## 🎯 When to Use New Approach

✅ Use **New Approach** when:
- Managing multiple environments (dev, stg, prod)
- Deploying to multiple AWS regions
- Planning to reuse code for multiple projects
- Want consistent infrastructure definitions
- Need to scale infrastructure quickly
- Want to minimize maintenance burden
- Care about code quality & consistency

---

## Summary Matrix

| Aspect | Old Approach | New Approach |
|--------|-------------|-------------|
| **Code Duplication** | 67-98% | 0% |
| **Maintenance** | High (multiple copies) | Low (single source) |
| **Reusability** | Limited | Excellent |
| **Scaling** | Difficult | Easy |
| **Clarity** | Confusing | Clear |
| **Commands** | Navigation required | Simple scripts |
| **Learning Curve** | Steep | Gentle |
| **Team Onboarding** | Slow | Fast |
| **Risk of Errors** | High | Low |

