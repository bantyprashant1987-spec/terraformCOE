# 🚀 START HERE - Terraform Infrastructure Guide

## ⚡ 30-Second Quickstart

```bash
# 1. Edit configuration
nano env/dev.tfvars

# 2. Preview changes  
terraform plan -var-file="env/dev.tfvars"

# 3. Create infrastructure
terraform apply -var-file="env/dev.tfvars"
```

Done! ✅

---

## 📂 Where to Go

### 🆕 **New User?**
→ Read [env/HOW_TO_USE.md](env/HOW_TO_USE.md) (30 seconds)

### 👨‍💼 **Team Lead?**
→ Read [env/README.md](env/README.md) (5 minutes)

### 📊 **Choosing Environment?**
→ Read [env/ENVIRONMENTS.md](env/ENVIRONMENTS.md) (10 minutes)

### ✏️ **Want to Edit Files?**
→ Edit [env/dev.tfvars](env/dev.tfvars) (your config)

### 🆕 **Need New Environment?**
→ Read [env/SETUP_NEW_ENVIRONMENT.md](env/SETUP_NEW_ENVIRONMENT.md)

### 📚 **All Variables Explained?**
→ Read [env/template.tfvars](env/template.tfvars)

### ✅ **What Changed?**
→ Read [env/REORGANIZATION_COMPLETE.md](env/REORGANIZATION_COMPLETE.md)

---

## 🎯 File Organization

```
✅ EDIT THESE:           (Your Configuration)
   env/dev.tfvars       ← Development
   env/staging.tfvars   ← Staging
   env/prod.tfvars      ← Production (India)
   env/prod-use1.tfvars ← Production (USA)
   env/prod-euw1.tfvars ← Production (Europe)
   env/dr.tfvars        ← Disaster Recovery

❌ DON'T EDIT THESE:     (Infrastructure Code)
   main.tf              ← Entry point (read comments)
   locals.tf            ← Naming conventions
   vpc.tf               ← Networking
   alb.tf               ← Load balancer
   airflow.tf           ← Airflow
   variables.tf         ← Parameters
   outputs.tf           ← Results
   versions.tf          ← Provider config
```

---

## 💡 Key Concepts

**Variable File (.tfvars):**
A configuration file where you specify:
- Environment name (dev, prod, etc.)
- Instance count (how many Airflow instances)
- Instance type (size: micro, small, medium, large)
- Region (India, USA, Europe)

**Terraform Plan:**
- Preview what will be created
- Run BEFORE apply
- No cost, no risk

**Terraform Apply:**
- Actually creates infrastructure
- COSTS MONEY
- Takes 10 minutes

---

## 🔄 Commands Cheat Sheet

```bash
# Preview (safe, no cost)
terraform plan -var-file="env/dev.tfvars"

# Create (costs money!)
terraform apply -var-file="env/dev.tfvars"

# See what was created
terraform output

# Delete (frees up money)
terraform destroy -var-file="env/dev.tfvars"

# Change environment (use prod instead of dev)
terraform apply -var-file="env/prod.tfvars"
```

---

## 🏗️ Architecture

```
Internet
   ↓ (80/443)
   ↓
┌──────────────────┐
│ ALB (Public)     │  ← Accessible from internet
│ Load Balancer    │  ← Routes traffic
└────────┬─────────┘
         │
      Target Group
         │
┌──────────────────┐
│ Airflow (Private)│  ← NOT accessible from internet
│ Port 8080        │  ← Accessible only from ALB
│ (2+ instances)   │  ← High availability
└──────────────────┘
```

---

## ⚠️ Important Rules

✅ **DO:**
- Edit files in `env/` folder
- Run `terraform plan` before `apply`
- Use different .tfvars for each environment
- Keep backups of your .tfvars files

❌ **DON'T:**
- Edit `.tf` files unless you're a Terraform expert
- Run `terraform apply` without checking `plan` first
- Use same .tfvars for different environments
- Forget to run `terraform destroy` when done testing

---

## 📞 Quick Help

| Problem | Solution |
|---------|----------|
| "I don't know where to start" | → env/HOW_TO_USE.md |
| "I need to change instance size" | → Edit env/dev.tfvars |
| "What's each environment?" | → env/ENVIRONMENTS.md |
| "I need new environment" | → env/SETUP_NEW_ENVIRONMENT.md |
| "All variables explained" | → env/template.tfvars |
| "Infrastructure won't create" | → Check terraform plan output |
| "How do I access Airflow?" | → terraform output (get ALB URL) |

---

## 🎓 Learning Path

### Day 1: Basics (15 minutes)
1. Read: [env/HOW_TO_USE.md](env/HOW_TO_USE.md)
2. Read: [env/README.md](env/README.md)
3. Run: `terraform plan -var-file="env/dev.tfvars"`

### Day 2: Understanding (15 minutes)
1. Read: [env/ENVIRONMENTS.md](env/ENVIRONMENTS.md)
2. Review: [env/dev.tfvars](env/dev.tfvars)
3. Run: `terraform apply -var-file="env/dev.tfvars"`

### Day 3: Advanced (20 minutes)
1. Read: [env/SETUP_NEW_ENVIRONMENT.md](env/SETUP_NEW_ENVIRONMENT.md)
2. Create: New environment file
3. Test: `terraform plan -var-file="env/my-env.tfvars"`

### Day 4: Production Ready (30 minutes)
1. Deploy to staging
2. Test everything
3. Deploy to production
4. Monitor infrastructure

---

## ✨ What Makes This Easy

✅ **For Non-Terraform Developers:**
- No need to understand Terraform syntax
- Just edit simple configuration files
- Clear documentation for each environment

✅ **For Operations:**
- Separate environments for dev/staging/prod
- Multi-region support (India, USA, Europe)
- Disaster recovery built-in

✅ **For Managers:**
- Clear cost breakdown per environment
- Easy to add/remove environments
- Audit trail with version control

---

## 🚀 Get Started Now

1. **Pick your environment:**
   - Development? → `env/dev.tfvars`
   - Testing? → `env/staging.tfvars`
   - Production? → `env/prod.tfvars`

2. **Edit the file:**
   ```bash
   nano env/dev.tfvars
   ```

3. **Change what you need:**
   - project_name
   - environment
   - instance_count
   - instance_type

4. **Run terraform:**
   ```bash
   terraform plan -var-file="env/dev.tfvars"
   terraform apply -var-file="env/dev.tfvars"
   ```

5. **Access infrastructure:**
   ```bash
   terraform output
   # Open ALB DNS in browser
   ```

**That's it! 🎉**

---

## 📖 Full Documentation Index

| Document | Purpose | Read Time |
|----------|---------|-----------|
| [env/HOW_TO_USE.md](env/HOW_TO_USE.md) | Quick start | 30 sec |
| [env/README.md](env/README.md) | Overview | 5 min |
| [env/ENVIRONMENTS.md](env/ENVIRONMENTS.md) | Environment details | 10 min |
| [env/template.tfvars](env/template.tfvars) | All variables | 10 min |
| [env/SETUP_NEW_ENVIRONMENT.md](env/SETUP_NEW_ENVIRONMENT.md) | Create new env | 15 min |
| [main.tf](main.tf) | Architecture | 10 min |

---

**Happy deploying! 🚀**

Questions? → Check the documentation above!
