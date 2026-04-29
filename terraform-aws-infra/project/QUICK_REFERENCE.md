# 🎯 QUICK REFERENCE - End User Cheat Sheet

## 📂 File Structure (5 Second Overview)

```
main.tf      → Read-only (documentation only)
locals.tf    → Naming conventions (don't touch)
vpc.tf       → Networking (don't touch)
alb.tf       → Load Balancer (don't touch)
airflow.tf   → Airflow + Mapping (don't touch)
variables.tf → Parameter definitions (rarely modify)
outputs.tf   → Resource details (read-only)
versions.tf  → Provider config (don't touch)
dev.tfvars   → 👈 MODIFY THIS! (your parameters)
```

---

## 📋 dev.tfvars - What to Change

### Basic Configuration
```hcl
# Project and environment
project_name = "acme"
environment = "dev"           # Change to: stg, prod
aws_region = "ap-south-1"     # Change to: us-east-1, eu-west-1

# Network
vpc_cidr_block = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
```

### Features
```hcl
enable_alb = true             # Enable/disable load balancer
enable_nat_gateway = true     # Enable private subnet internet
enable_airflow = true         # 👈 Enable Airflow
```

### Airflow Configuration ⭐
```hcl
enable_airflow = true                    # Turn on/off
airflow_instance_count = 2               # Number of instances (1-10)
airflow_instance_type = "t3.medium"      # Size (t3.micro, t3.small, t3.medium, t3.large, etc)
airflow_port = 8080                      # Port (usually 8080)
```

### HTTPS (Optional)
```hcl
acm_certificate_arn = ""     # Leave empty for HTTP only
# Or set to: "arn:aws:acm:ap-south-1:123456789:certificate/xyz"
```

---

## 🚀 Deployment Commands (Copy & Paste)

### Preview Changes
```bash
cd terraform-aws-infra/project
terraform plan -var-file="dev.tfvars"
```

### Create Infrastructure
```bash
terraform apply -var-file="dev.tfvars"
# Type: yes when asked
```

### View Resources Created
```bash
terraform output
```

### Delete Infrastructure
```bash
terraform destroy -var-file="dev.tfvars"
# Type: yes when asked
```

---

## 🔍 Common Changes

### Add More Airflow Instances
```hcl
airflow_instance_count = 2  →  3
# Then: terraform apply -var-file="dev.tfvars"
```

### Disable Airflow Temporarily
```hcl
enable_airflow = true  →  false
# Then: terraform apply -var-file="dev.tfvars"
```

### Change Instance Type (Larger)
```hcl
airflow_instance_type = "t3.medium"  →  "t3.large"
# Then: terraform apply -var-file="dev.tfvars"
```

### Switch to Different Region
```hcl
aws_region = "ap-south-1"  →  "us-east-1"
# Then: terraform apply -var-file="dev.tfvars"
```

### Enable HTTPS
```hcl
acm_certificate_arn = ""  →  "arn:aws:acm:region:account:certificate/id"
# Then: terraform apply -var-file="dev.tfvars"
```

---

## 📊 Architecture Diagram

```
Internet Users
        ↓
    (port 80/443)
        ↓
┌─────────────────────────┐
│   ALB (Public Subnet)   │
│ acme-dev-aps1-alb       │
└────────────┬────────────┘
             │
    (listener rule)
             │
┌────────────────────────────────┐
│   Target Group (Airflow)       │
│ Port 80 → Airflow Port 8080    │
└────────────┬───────────────────┘
             │
      (port 8080)
             │
┌────────────────────────────────┐
│  Airflow Instances             │
│  (Private Subnets)             │
├────────────────────────────────┤
│ acme-dev-aps1-airflow-1        │
│ 10.0.10.5:8080                 │
│                                │
│ acme-dev-aps1-airflow-2        │
│ 10.0.10.6:8080                 │
└────────────────────────────────┘

KEY: Security group blocks ALL except ALB!
     So Airflow is PRIVATE but accessible through ALB.
```

---

## 📈 Instance Type Reference

```
t3.micro    → Tiny (free tier, very slow)
t3.small    → Small (cheap, good for testing)
t3.medium   → Medium (recommended for Airflow)
t3.large    → Large (fast, more expensive)
t3.xlarge   → Extra Large (very expensive)

m5.large    → General Purpose (good alternative)
m5.xlarge   → General Purpose (larger)
```

---

## 🌍 AWS Region Codes

```
ap-south-1   → Mumbai, India (aps1)
us-east-1    → Virginia, USA (use1)
us-west-2    → Oregon, USA (usw2)
eu-west-1    → Ireland, Europe (euw1)
eu-central-1 → Frankfurt, Europe (euc1)
```

---

## 🔗 File Locations

```
Edit parameters:
→ dev.tfvars

View Airflow + ALB mapping:
→ airflow.tf (lines 140-144)

Understand architecture:
→ main.tf (top comments)

Detailed guide:
→ README_STRUCTURE.md
```

---

## ✅ Deployment Checklist

Before running `terraform apply`:

- [ ] Edit dev.tfvars with your values
- [ ] Run `terraform plan` and review output
- [ ] Check AWS credentials: `aws sts get-caller-identity`
- [ ] Verify Terraform version: `terraform --version` (≥ 1.7.0)
- [ ] You're in correct folder: `pwd` (ends in `/project`)

During `terraform apply`:

- [ ] Watch the progress (shows each resource created)
- [ ] Takes 8-12 minutes
- [ ] Don't interrupt with Ctrl+C

After creation:

- [ ] Run `terraform output`
- [ ] Copy ALB DNS name
- [ ] Open in browser: `http://your-alb-dns-name`
- [ ] Login: admin / admin

---

## 🚨 If Something Goes Wrong

### Error: "No valid credential sources found"
```bash
aws configure
# Enter your AWS access key and secret
```

### Error: "S3 bucket does not exist"
```bash
# Create S3 bucket for state
aws s3api create-bucket \
  --bucket acme-tfstate-dev-aps1 \
  --region ap-south-1
```

### Error: "Permission denied"
```bash
# Ask AWS admin for IAM permissions:
# - EC2, ELB, IAM, S3, DynamoDB
```

### Error in Terraform syntax
```bash
# Check syntax
terraform validate

# Format code
terraform fmt
```

### Airflow not accessible
```bash
# Check if created
terraform output | grep airflow

# Check security group (should allow ALB only)
# File: airflow.tf lines 47-49
```

---

## 📞 Quick Help

| Problem | Solution |
|---------|----------|
| Can't find a setting | Search in dev.tfvars |
| Want to understand ALB→Airflow mapping | Read airflow.tf lines 140-144 |
| Need to add new service | Create new .tf file like `redis.tf` |
| Terraform syntax error | Run `terraform validate` |
| Infrastructure creation failed | Check `terraform apply` output for reason |
| Airflow won't start | Check scripts/airflow_setup.sh |
| Instance too slow | Change `airflow_instance_type` to larger |
| Want HTTPS | Add `acm_certificate_arn` to dev.tfvars |

---

## 🎯 End User Workflow (5 Steps)

```
1. EDIT
   vim dev.tfvars
   Set: enable_airflow = true
   Set: airflow_instance_count = 2

2. PLAN
   terraform plan -var-file="dev.tfvars"
   Review output (should show 25+ resources)

3. APPLY
   terraform apply -var-file="dev.tfvars"
   Wait 10 minutes (watch progress)

4. OUTPUT
   terraform output
   Copy ALB DNS name

5. ACCESS
   Open browser: http://your-alb-dns-name
   Login: admin / admin
```

---

## 💡 Pro Tips

✅ Always run `terraform plan` before `apply`

✅ Save `terraform output` to a file:
```bash
terraform output > resources.txt
```

✅ Change one thing at a time, test it

✅ For production: Use `prod.tfvars` instead of `dev.tfvars`

✅ Keep backups of your .tfvars files

✅ Document why you made each change

✅ Use same Terraform version across team

✅ Review git commits of .tfvars changes

---

## 🚀 Ready to Deploy?

### Quick Start (1 minute)
```bash
cd terraform-aws-infra/project
cat dev.tfvars                           # Review current settings
terraform plan -var-file="dev.tfvars"   # Preview changes
terraform apply -var-file="dev.tfvars"  # Create infrastructure
terraform output                         # See what was created
```

### Full Deployment (30 minutes)
```bash
1. Edit dev.tfvars (2 min)
2. terraform plan (3 min)
3. Review output (5 min)
4. terraform apply (10 min)
5. terraform output (1 min)
6. Test access (5 min)
```

---

## 📚 For More Details

- **Architecture Overview:** Read `main.tf`
- **File-by-File Guide:** Read `README_STRUCTURE.md`
- **Full Summary:** Read `REORGANIZATION_SUMMARY.md`
- **Deployment Commands:** Read `QUICK_START_COMMANDS.md`

---

**Happy Deploying! 🚀**

Questions? Start with README_STRUCTURE.md
