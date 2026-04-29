# 🚀 ONE-PAGE CHEAT SHEET

## Quick Create & Destroy

```bash
# 1. GO TO FOLDER
cd terraform-aws-infra/project

# 2. CHECK AWS (verify credentials work)
aws sts get-caller-identity

# 3. INITIALIZE (first time only)
terraform init

# 4. PREVIEW (see what will be created)
terraform plan -var-file="dev.tfvars"

# 5. CREATE INFRASTRUCTURE
terraform apply -var-file="dev.tfvars"
# (Type: yes when asked)

# 6. VIEW WHAT WAS CREATED
terraform output

# 7. DELETE INFRASTRUCTURE
terraform destroy -var-file="dev.tfvars"
# (Type: yes when asked)
```

---

## ⏱️ Time Breakdown

- Navigate: 5 seconds
- Check AWS: 5 seconds  
- Init: 2 minutes (first time only)
- Plan: 2 minutes
- Create: 10 minutes
- View outputs: 5 seconds
- Delete: 10 minutes
- **TOTAL: ~25 minutes**

---

## 🎯 Choose Your Environment

```bash
# Development (small, fast, cheap)
terraform apply -var-file="dev.tfvars"

# Staging (medium, mirrors production)
terraform apply -var-file="staging.tfvars"

# Production Mumbai (large, deletion protected)
terraform apply -var-file="prod.tfvars"

# Production USA (high availability)
terraform apply -var-file="prod-use1.tfvars"

# Production Europe (GDPR compliant)
terraform apply -var-file="prod-euw1.tfvars"

# Disaster Recovery (warm standby)
terraform apply -var-file="dr.tfvars"
```

---

## 📊 What Gets Created

✅ VPC (Virtual Network)
✅ Subnets (Public + Private)
✅ Load Balancer (ALB)
✅ Security Groups (Firewall)
✅ NAT Gateway (Private internet access)
✅ Internet Gateway (Public internet access)
✅ Route Tables (Network routing)
✅ Auto-tagging (all resources tagged)
✅ Auto-naming (acme-dev-aps1-vpc)

**Total: ~25 AWS resources**

---

## 🔄 Complete Cycle

```
START
  │
  ├─► Plan (terraform plan)
  │   └─ Shows what will happen
  │
  ├─► Create (terraform apply -var-file="...")
  │   └─ Wait 10 minutes
  │   └─ 25 resources created ✓
  │
  ├─► Verify (terraform output)
  │   └─ See VPC ID, ALB DNS, etc
  │
  ├─► Delete (terraform destroy -var-file="...")
  │   └─ Wait 5-10 minutes
  │   └─ All resources deleted ✓
  │
  └─► DONE!
```

---

## 🔴 IF SOMETHING FAILS

| Error | Solution |
|-------|----------|
| "No AWS credentials" | `aws configure` |
| "S3 bucket not found" | Create bucket first (see guide) |
| "Permission denied" | Ask AWS admin for permissions |
| "State locked" | Wait 30 sec or force-unlock |
| "Cannot destroy prod" | Disable deletion_protection first |

---

## ✅ Verification Steps

**Before creating:**
```bash
aws sts get-caller-identity      # Verify AWS access
terraform --version              # Verify Terraform installed (>= 1.7.0)
pwd                             # Verify you're in project folder
```

**After creating:**
```bash
terraform output                # See VPC ID, ALB DNS, etc
aws ec2 describe-vpcs           # Verify VPC in AWS console
```

**After destroying:**
```bash
terraform state list            # Should be empty
aws ec2 describe-vpcs           # Should show no VPCs
```

---

## 📝 Commands Cheat Sheet

| Command | What It Does |
|---------|-------------|
| `terraform init` | Setup (first time only) |
| `terraform validate` | Check syntax errors |
| `terraform plan` | Preview changes (safe) |
| `terraform apply` | **Create resources** |
| `terraform output` | Show resource details |
| `terraform destroy` | **Delete resources** |
| `terraform refresh` | Update state from AWS |
| `terraform state list` | Show managed resources |

---

## 🎬 Example Workflow

```bash
# Step 1: Navigate
$ cd terraform-aws-infra/project

# Step 2: Verify AWS
$ aws sts get-caller-identity
{
    "Account": "123456789012",
    "UserId": "AIDAI...",
    "Arn": "arn:aws:iam::123456789012:user/devops"
}

# Step 3: Initialize
$ terraform init
Terraform has been successfully configured!

# Step 4: Plan
$ terraform plan -var-file="dev.tfvars"
Plan: 25 to add, 0 to change, 0 to destroy.

# Step 5: Create
$ terraform apply -var-file="dev.tfvars"
Do you want to perform these actions? (yes/no) yes
Apply complete! Resources: 25 added, 0 changed, 0 destroyed.

# Step 6: View
$ terraform output
vpc_id = "vpc-0a1b2c3d4e5f6g7h8"
alb_dns_name = "acme-dev-aps1-alb-123.ap-south-1.elb.amazonaws.com"

# Step 7: Destroy
$ terraform destroy -var-file="dev.tfvars"
Do you want to perform these actions? (yes/no) yes
Destroy complete! Resources: 25 destroyed.
```

---

## 🎯 Key Points

✅ **One command to create:** `terraform apply -var-file="env.tfvars"`

✅ **One command to destroy:** `terraform destroy -var-file="env.tfvars"`

✅ **No manual naming** - Auto-generated: acme-dev-aps1-vpc

✅ **No manual tagging** - Auto-tagged: Project, Environment, ManagedBy

✅ **Same code everywhere** - dev, staging, prod all use main.tf

✅ **Different parameters** - Only .tfvars changes per environment

---

## 💡 Pro Tips

1. **Always plan first:** See what will change before applying
2. **Review carefully:** Read the plan output fully
3. **Type yes slowly:** Don't rush when asked for confirmation
4. **Watch the progress:** See resources being created
5. **Save outputs:** Use `terraform output > outputs.txt`
6. **Check state:** `terraform state list` to see what's managed
7. **Destroy when done:** Clean up to avoid unnecessary AWS costs

---

## 📞 Troubleshooting Flowchart

```
Something broke?
    │
    ├─ Error message has "credential"?  ──► aws configure
    │
    ├─ Error message has "S3"?  ────────► Create S3 bucket
    │
    ├─ Error message has "permission"?  ► Ask AWS admin
    │
    ├─ Stuck applying?  ────────────────► Wait 5 minutes, check logs
    │
    ├─ Cannot destroy?  ────────────────► Check deletion_protection
    │
    └─ Still stuck?  ───────────────────► Read QUICK_START_COMMANDS.md
```

---

## 🚀 Ready to Deploy?

```bash
cd terraform-aws-infra/project
terraform apply -var-file="dev.tfvars"
```

**One command. One minute to start. Done in 10 minutes.** 🎉

