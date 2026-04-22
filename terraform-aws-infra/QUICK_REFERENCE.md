# Quick Reference - Runtime Parameters

## The Concept

Same code, different parameters.

```bash
./deploy.sh [options] -a apply

# Parameters passed at runtime
# Code never changes
# One main.tf rules them all
```

---

## Common Commands

### Deploy to Development

```powershell
# Windows PowerShell
.\deploy.ps1 -Environment dev -Action apply

# Linux/Mac Bash
./deploy.sh -e dev -a apply
```

### Deploy to Production

```powershell
.\deploy.ps1 -Environment prod -Action apply

./deploy.sh -e prod -a apply
```

### Deploy to Different Region

```powershell
# Production in us-east-1
.\deploy.ps1 -Environment prod -Region us-east-1 -Action apply

# Production in eu-west-1
.\deploy.ps1 -Environment prod -Region eu-west-1 -Action apply

./deploy.sh -e prod -r us-east-1 -a apply
./deploy.sh -e prod -r eu-west-1 -a apply
```

### Deploy for Different Company

```powershell
# Company 1
.\deploy.ps1 -Project acme -Environment prod -Action apply

# Company 2 (same code!)
.\deploy.ps1 -Project techcorp -Environment prod -Action apply

./deploy.sh -p acme -e prod -a apply
./deploy.sh -p techcorp -e prod -a apply
```

### Deploy with Custom Network

```powershell
# Dev with custom CIDR
.\deploy.ps1 -Environment dev -VpcCidr 10.0.0.0/16 -Action apply

# Staging with different CIDR
.\deploy.ps1 -Environment stg -VpcCidr 10.1.0.0/16 -Action apply

# Prod with different CIDR
.\deploy.ps1 -Environment prod -VpcCidr 10.2.0.0/16 -Action apply

./deploy.sh -e dev --vpc-cidr 10.0.0.0/16 -a apply
./deploy.sh -e stg --vpc-cidr 10.1.0.0/16 -a apply
./deploy.sh -e prod --vpc-cidr 10.2.0.0/16 -a apply
```

---

## Available Parameters

| Parameter | Short | Default | Description |
|-----------|-------|---------|-------------|
| `-Environment` | `-e` | `dev` | Environment: dev, stg, prod, dr |
| `-Region` | `-r` | `ap-south-1` | AWS region: ap-south-1, us-east-1, etc. |
| `-RegionCode` | `-c` | Auto | Region code: aps1, use1, euw1 (auto-generated) |
| `-VpcCidr` | - | `10.0.0.0/16` | VPC CIDR block |
| `-Project` | `-p` | `acme` | Project/company name |
| `-Action` | `-a` | `plan` | Action: init, plan, apply, destroy, validate |
| `-BackendBucket` | `-b` | Auto | S3 backend bucket name |

---

## Workflows

### First Time Deployment

```bash
# Step 1: Initialize
./deploy.sh -e dev -a init

# Step 2: Plan
./deploy.sh -e dev -a plan

# Step 3: Apply
./deploy.sh -e dev -a apply

# Step 4: Get outputs
./deploy.sh -e dev -a output
```

### Deploy to Multiple Environments

```bash
# All three environments use same code
./deploy.sh -e dev -a apply
./deploy.sh -e stg -a apply
./deploy.sh -e prod -a apply
```

### Deploy to Multiple Regions

```bash
# Same environment in different regions
./deploy.sh -e prod -r ap-south-1 -a apply
./deploy.sh -e prod -r us-east-1 -a apply
./deploy.sh -e prod -r eu-west-1 -a apply
```

### Deploy for Multiple Projects

```bash
# Same code for different companies
./deploy.sh -p acme -e prod -a apply
./deploy.sh -p techcorp -e prod -a apply
./deploy.sh -p startup -e prod -a apply
```

### Update Infrastructure (All Environments)

```bash
# Edit main.tf once
# Redeploy everywhere

./deploy.sh -e dev -a apply
./deploy.sh -e stg -a apply
./deploy.sh -e prod -a apply

# Or across regions
./deploy.sh -e prod -r ap-south-1 -a apply
./deploy.sh -e prod -r us-east-1 -a apply
./deploy.sh -e prod -r eu-west-1 -a apply
```

---

## Important Notes

### Auto-Generated Backend Bucket Names
```
Format: {project}-tfstate-{environment}-{region_code}

Examples:
acme-tfstate-dev-aps1       (dev in Mumbai)
acme-tfstate-prod-use1      (prod in Virginia)
techcorp-tfstate-dev-aps1   (dev for different company)
```

### Auto-Generated Resource Names
```
Format: {project}-{environment}-{region_code}-{service}

Examples:
acme-dev-aps1-vpc
acme-dev-aps1-alb
acme-prod-use1-vpc
techcorp-dev-aps1-alb
```

### Auto-Generated Region Codes
```
ap-south-1      → aps1
us-east-1       → use1
us-west-2       → usw2
eu-west-1       → euw1
eu-central-1    → euc1
ap-southeast-1  → apse1
ap-northeast-1  → apne1
```

---

## Examples by Use Case

### Use Case 1: Small Team, Single Project

```bash
# Just deploy to dev, stg, prod
./deploy.sh -e dev -a apply
./deploy.sh -e stg -a apply
./deploy.sh -e prod -a apply
```

### Use Case 2: Multi-Region

```bash
# Same project, different regions
./deploy.sh -e prod -r ap-south-1 -a apply
./deploy.sh -e prod -r us-east-1 -a apply
./deploy.sh -e prod -r eu-west-1 -a apply
```

### Use Case 3: Managed Services (Multiple Clients)

```bash
# Client 1
./deploy.sh -p client-1 -e prod -a apply

# Client 2
./deploy.sh -p client-2 -e prod -a apply

# Client 3
./deploy.sh -p client-3 -e prod -a apply

# Same code, different parameters
```

### Use Case 4: Complex Setup (Multiple Projects + Regions + Environments)

```bash
# Company A - Multiple environments in Mumbai
./deploy.sh -p companyA -e dev -r ap-south-1 -a apply
./deploy.sh -p companyA -e stg -r ap-south-1 -a apply
./deploy.sh -p companyA -e prod -r ap-south-1 -a apply

# Company A - Disaster Recovery in Virginia
./deploy.sh -p companyA -e dr -r us-east-1 -a apply

# Company B - Production in EU
./deploy.sh -p companyB -e prod -r eu-west-1 -a apply
```

---

## Troubleshooting

| Problem | Solution |
|---------|----------|
| "Backend not configured" | Run `./deploy.sh -e dev -a init` first |
| "S3 bucket exists" | Normal - state already migrated |
| "Invalid region" | Use full name: `us-east-1` not `use1` |
| "CIDR conflict" | Use different `--vpc-cidr` per deployment |

---

## Full Help

### PowerShell
```powershell
Get-Help .\deploy.ps1 -Full
```

### Bash
```bash
./deploy.sh --help
```

---

## Summary

- ✅ ONE code file (main.tf)
- ✅ All parameters passed at runtime
- ✅ No separate files per environment/region/project
- ✅ True reusability - one command handles everything
- ✅ Auto-naming, auto-backend-bucket, auto-region-code

**That's it. That's enterprise-grade infrastructure-as-code.**

