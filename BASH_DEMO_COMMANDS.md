# 🎬 BASH DEMO - Manual Commands

## Copy & Paste These Commands One-by-One in Git Bash

---

## 🟢 STEP 1: Navigate to Project

```bash
cd terraform-aws-infra/project
```

**Expected output:**
```
C:/Users/PrashantKumar6/Documents/Prashant/terraformcoe/terraform-aws-infra/project $
```

---

## 🟢 STEP 2: Verify AWS Access

```bash
aws sts get-caller-identity
```

**Expected output:**
```json
{
    "Account": "123456789012",
    "UserId": "AIDAI...",
    "Arn": "arn:aws:iam::123456789012:user/devops"
}
```

**✅ If you see this, AWS credentials are working!**

---

## 🟢 STEP 3: Initialize Terraform (First Time Only)

```bash
terraform init
```

**Expected output:**
```
Terraform has been successfully configured!
```

**⏱️ Takes: ~1-2 minutes**

---

## 🟢 STEP 4: Validate Configuration

```bash
terraform validate
```

**Expected output:**
```
Success! The configuration is valid.
```

---

## 🟢 STEP 5: Plan Deployment (Preview)

```bash
terraform plan -var-file="dev.tfvars" -out=tfplan
```

**Expected output:**
```
Plan: 25 to add, 0 to change, 0 to destroy.
```

**What to look for:**
- ✅ Plan: 25 to add (VPC, subnets, ALB, security groups, etc.)
- ✅ No errors
- ✅ Saved to tfplan file

---

## 🔴 STEP 6: CREATE Infrastructure (Takes 5-8 Minutes)

```bash
terraform apply tfplan
```

**What happens:**
```
aws_vpc.main: Creating...
aws_subnet.public[0]: Creating...
aws_subnet.private[0]: Creating...
aws_lb.main: Creating...
...
Apply complete! Resources: 25 added, 0 changed, 0 destroyed.
```

**⏱️ Takes: ~5-8 minutes**

**Watch the progress:** Terraform shows each resource being created in real-time.

---

## 📊 STEP 7: View Your Infrastructure

```bash
terraform output
```

**Expected output:**
```
alb_dns_name = "acme-dev-aps1-alb-1234567890.ap-south-1.elb.amazonaws.com"
deployment_info = {
  "environment" = "dev"
  "project" = "acme"
  "region" = "ap-south-1"
}
public_subnet_ids = [
  "subnet-0a1b2c3d4e5f6g7h8",
  "subnet-1a2b3c4d5e6f7g8h9",
]
vpc_cidr_block = "10.0.0.0/16"
vpc_id = "vpc-0123456789abcdef0"
```

**Save this information** - it shows all your created resources!

---

## 🎯 STEP 8: Extract ALB DNS for Demo

```bash
terraform output -raw alb_dns_name
```

**Expected output:**
```
acme-dev-aps1-alb-1234567890.ap-south-1.elb.amazonaws.com
```

**Copy this and show to your audience:**
```
http://acme-dev-aps1-alb-1234567890.ap-south-1.elb.amazonaws.com
```

---

## ⏳ STEP 9: Let It Run (Demo Time)

**Keep infrastructure running for 2-5 minutes while you:**
- Show AWS Console
- Show the ALB in EC2 dashboard
- Show VPC configuration
- Show security groups
- Explain the architecture

```bash
# Wait 2 minutes (optional)
sleep 120
```

Or just let it run while you demo!

---

## 🧹 STEP 10: DESTROY Infrastructure (Takes 5-10 Minutes)

```bash
terraform destroy -var-file="dev.tfvars" -auto-approve
```

**What happens:**
```
aws_lb_listener.https: Destroying...
aws_security_group.alb: Destroying...
aws_subnet.public[0]: Destroying...
aws_vpc.main: Destroying...
...
Destroy complete! Resources: 25 destroyed.
```

**⏱️ Takes: ~5-10 minutes**

---

## ✅ STEP 11: Verify Everything is Destroyed

```bash
terraform state list
```

**Expected output:**
```
(empty - no resources listed)
```

**Or check in AWS Console:**
```bash
aws ec2 describe-vpcs --region ap-south-1
```

Should show no VPC named `acme-dev-aps1-vpc`

---

## 📊 Complete Timeline

```
┌────────────────────────────────────┬────────┐
│ Action                             │ Time   │
├────────────────────────────────────┼────────┤
│ Navigate to folder                 │ 5 sec  │
│ Check AWS credentials              │ 5 sec  │
│ terraform init                     │ 1 min  │
│ terraform plan                     │ 2 min  │
│ terraform apply (CREATE)           │ 5-8 min│
│ View outputs                       │ 5 sec  │
│ Demo/Show infrastructure           │ 2-5 min│
│ terraform destroy (CLEANUP)        │ 5-10min│
│ Verify cleanup                     │ 1 min  │
├────────────────────────────────────┼────────┤
│ TOTAL                              │ 17-27  │
│                                    │ minutes│
└────────────────────────────────────┴────────┘
```

---

## 🎬 DEMO TALKING POINTS

### While Creating (5-8 minutes):

```
"I'm deploying infrastructure across AWS using Terraform.
 Watch as Terraform creates:
 
 ✅ VPC (Virtual Private Cloud)
 ✅ Subnets (public and private)
 ✅ Application Load Balancer
 ✅ Security Groups (firewall)
 ✅ NAT Gateway
 ✅ Route Tables
 
 All from ONE single main.tf file using dev.tfvars parameters.
 No code changes needed - just different variables per environment!"
```

### While Showing Output (30 seconds):

```
"Here's what was created:
 
 • VPC ID: vpc-0123456789abcdef0
 • ALB DNS: acme-dev-aps1-alb-1234567890.ap-south-1.elb.amazonaws.com
 • Subnets: 4 subnets across 2 availability zones
 • Security: All resources auto-tagged and auto-named
 
 Notice the naming pattern: acme-dev-aps1-*
 This is auto-generated from: {project}-{environment}-{region_code}-{service}
 
 No manual naming = No human errors!"
```

### While Destroying (5-10 minutes):

```
"Now let's clean up. One command destroys EVERYTHING:
 
 terraform destroy -var-file="dev.tfvars"
 
 Watch as all 25 resources are deleted in the correct order:
 - Dependencies are resolved automatically
 - ALB listener deleted first
 - Subnets last
 - State file remains in S3 for next deployment
 
 This ensures zero orphaned resources."
```

---

## 🚀 FULL ONE-LINER DEMO (Super Fast)

```bash
# All-in-one (takes 15-25 minutes)
cd terraform-aws-infra/project && \
aws sts get-caller-identity && \
terraform init && \
terraform plan -var-file="dev.tfvars" -out=tfplan && \
terraform apply tfplan && \
terraform output && \
echo "⏳ Demo running for 2 minutes..." && \
sleep 120 && \
terraform destroy -var-file="dev.tfvars" -auto-approve && \
echo "✅ Demo complete!"
```

---

## 🎯 SHORTCUT COMMANDS

### Just Create (no destroy)
```bash
cd terraform-aws-infra/project
terraform init
terraform apply -var-file="dev.tfvars" -auto-approve
terraform output
```

### Just Destroy
```bash
cd terraform-aws-infra/project
terraform destroy -var-file="dev.tfvars" -auto-approve
```

### Plan Only (safe preview)
```bash
cd terraform-aws-infra/project
terraform plan -var-file="dev.tfvars"
```

### Show Current Resources
```bash
cd terraform-aws-infra/project
terraform state list
terraform show
```

---

## 💡 PRO TIPS FOR DEMOS

1. **Run init in advance** - Don't do this live. Do it before the demo.

2. **Show the plan first** - Always `terraform plan` before apply to verify.

3. **Have browser ready** - Open AWS Console to show resources being created in real-time.

4. **Copy ALB DNS beforehand** - Run `terraform output -raw alb_dns_name` to have the DNS ready.

5. **Time the demo** - If it's 5-min demo, skip the "show ALB working" part. Just create and destroy.

6. **Use `-auto-approve`** - Skips the "yes" confirmation for faster demos:
   ```bash
   terraform apply -var-file="dev.tfvars" -auto-approve
   terraform destroy -var-file="dev.tfvars" -auto-approve
   ```

7. **Record the outputs** - Take screenshots of `terraform output` for your slides.

8. **Explain the DRY principle** - Show them the SAME main.tf is used for all environments:
   ```bash
   # All use same main.tf, different tfvars:
   terraform apply -var-file="dev.tfvars"        # Dev
   terraform apply -var-file="prod.tfvars"       # Prod
   # ^ SAME CODE, different parameters!
   ```

---

## ❌ COMMON DEMO MISTAKES

| Mistake | What to Do |
|---------|-----------|
| ❌ Forget `terraform init` | Always run first |
| ❌ Miss AWS credentials | Run `aws configure` beforehand |
| ❌ Run on prod by accident | ALWAYS use `dev.tfvars` for demos |
| ❌ Leave infrastructure running | Remember to `destroy` to save costs |
| ❌ Forget to mention state locking | Show S3 backend benefits |
| ❌ Don't show the code | Have main.tf open in editor |

---

## 🎬 SAMPLE 10-MINUTE DEMO SCRIPT

```bash
# 0:00 - Start
echo "👋 Hello! I'm showing you Terraform infrastructure automation."
echo ""

# 0:30 - Navigate
cd terraform-aws-infra/project
echo "📍 We're in: terraform-aws-infra/project"
echo "🔍 Files here: main.tf (infrastructure code), dev.tfvars (dev parameters)"
echo ""

# 1:00 - Check AWS
aws sts get-caller-identity
echo "✅ Connected to AWS account 123456789012"
echo ""

# 1:30 - Initialize
terraform init
echo "✅ Terraform ready with AWS provider"
echo ""

# 2:00 - Show plan
terraform plan -var-file="dev.tfvars" -out=tfplan
echo "📋 Plan shows: 25 resources to create"
echo "🔍 Notice: VPC, Subnets, ALB, Security Groups, NAT Gateway"
echo ""

# 3:00 - CREATE
echo "🔨 Creating infrastructure now..."
terraform apply tfplan
echo "✅ Done! All 25 resources created in ~5 minutes"
echo ""

# 8:00 - Show outputs
terraform output
echo "📊 Key outputs:"
echo "   • VPC: vpc-0123456789abcdef0"
echo "   • ALB: acme-dev-aps1-alb-1234567890.ap-south-1.elb.amazonaws.com"
echo "   • Subnets: 4 subnets across 2 AZs"
echo ""

# 8:30 - Explain
echo "💡 Key Benefits:"
echo "   ✅ Single main.tf used for ALL environments"
echo "   ✅ Different .tfvars = different resources (dev vs prod)"
echo "   ✅ Auto-tagging = all resources tagged automatically"
echo "   ✅ Auto-naming = no manual naming errors"
echo "   ✅ State in S3 = team collaboration"
echo ""

# 9:00 - Destroy
echo "🧹 Cleaning up..."
terraform destroy -var-file="dev.tfvars" -auto-approve
echo "✅ All 25 resources destroyed"
echo "✅ No orphaned resources"
echo ""

# 10:00 - End
echo "🎉 Questions?"
```

---

## 📞 DEMO GOTCHAS

### If `terraform init` fails:
```bash
# Check AWS credentials
aws sts get-caller-identity

# Check Terraform version
terraform --version    # Should be >= 1.7.0

# Check S3 bucket exists (for state)
aws s3 ls | grep acme-tfstate
```

### If `terraform apply` fails:
```bash
# Check what resources exist already
aws ec2 describe-vpcs --region ap-south-1

# Check S3 state file
aws s3 ls s3://acme-tfstate-dev-aps1/

# Try planning again
terraform plan -var-file="dev.tfvars"
```

### If ALB DNS is not accessible:
```bash
# It may take 1-2 minutes to become available
# ALB needs to pass health checks first
# Check AWS Console > EC2 > Load Balancers

# Try again in 2 minutes
terraform output -raw alb_dns_name
```

---

## ✅ READY FOR DEMO?

Checklist:
- [ ] AWS credentials configured (`aws configure`)
- [ ] Terraform installed (`terraform --version` ≥ 1.7.0)
- [ ] In correct folder (`pwd` = `.../terraform-aws-infra/project`)
- [ ] dev.tfvars exists
- [ ] S3 bucket created for state
- [ ] DynamoDB table created for locking
- [ ] Copy `DEMO_BASH.sh` or use commands above

**You're ready! Run the demo!** 🚀
