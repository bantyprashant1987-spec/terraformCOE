# ============================================================================
# ✨ INFRASTRUCTURE AS CODE ENTRY POINT ✨
# ============================================================================
#
# 🎯 FOR END USERS: Never edit .tf files in this folder!
#    Only edit files in the 'env/' folder (see below)
#
# ============================================================================
# 📂 FOLDER STRUCTURE (What files do what)
# ============================================================================
#
# Infrastructure Code (read-only, do NOT edit):
#   └── locals.tf       → Naming conventions
#   └── vpc.tf          → Networking configuration
#   └── alb.tf          → Load balancer setup
#   └── airflow.tf      → Airflow instances + ALB mapping
#   └── variables.tf    → All parameters
#   └── outputs.tf      → Resource details
#   └── versions.tf     → Provider config
#
# Environment Configuration (EDIT THESE):
#   └── env/
#       ├── dev.tfvars           → Development (cheap, single instance)
#       ├── staging.tfvars       → Staging (medium, HA)
#       ├── prod.tfvars          → Production India (high cost, HA)
#       ├── prod-use1.tfvars     → Production USA (high cost, HA)
#       ├── prod-euw1.tfvars     → Production Europe (high cost, HA, GDPR)
#       └── dr.tfvars            → Disaster Recovery (backup)
#
# Documentation (Learn how to use):
#   └── env/
#       ├── README.md                   → Start here!
#       ├── HOW_TO_USE.md               → Quick 30-second guide
#       ├── template.tfvars             → All variables explained
#       ├── ENVIRONMENTS.md             → Detailed environment descriptions
#       └── SETUP_NEW_ENVIRONMENT.md    → Create new environments
#
# ============================================================================
# 🚀 QUICK START (3 STEPS)
# ============================================================================
#
# Step 1: Edit configuration
#    $ nano env/dev.tfvars
#    → Change: project_name, environment, instance_count, etc.
#
# Step 2: Preview what will be created
#    $ terraform plan -var-file="env/dev.tfvars"
#    → Review the output, make sure it looks right
#
# Step 3: Create infrastructure
#    $ terraform apply -var-file="env/dev.tfvars"
#    → Type 'yes' when asked
#    → Wait 10 minutes for infrastructure to be created
#
# ============================================================================
# 📋 COMMANDS YOU NEED
# ============================================================================
#
# Preview changes (safe, no cost):
#   $ terraform plan -var-file="env/dev.tfvars"
#
# Create infrastructure (COSTS MONEY!):
#   $ terraform apply -var-file="env/dev.tfvars"
#
# See what was created (outputs, URLs):
#   $ terraform output
#
# Delete infrastructure (frees up money):
#   $ terraform destroy -var-file="env/dev.tfvars"
#
# Change environment (use staging instead of dev):
#   $ terraform plan -var-file="env/staging.tfvars"
#
# ============================================================================
# 🎯 WHERE TO EDIT FOR DIFFERENT NEEDS
# ============================================================================
#
# Question                              Answer
# ─────────────────────────────────────────────────────────────────────
# How do I change instance size?        Edit env/dev.tfvars
# How do I enable more instances?       Edit env/dev.tfvars
# How do I switch to production?        Edit env/prod.tfvars
# How do I enable HTTPS?                Edit env/dev.tfvars → acm_certificate_arn
# How do I add new service?             Create new .tf file + add vars
# How do I change VPC CIDR?             Edit env/dev.tfvars
# How do I change security rules?       Modify .tf files (alb.tf, airflow.tf)
#
# TL;DR:  Edit env/*.tfvars for 99% of your needs!
#
# ============================================================================
# 🏗️ ARCHITECTURE DIAGRAM
# ============================================================================
#
#     Internet Users
#            ↓
#         80/443
#            ↓
#  ┌─────────────────────┐
#  │   ALB (Public)      │  ← Accessible from internet
#  │   Load Balancer     │  ← Balances traffic between Airflow instances
#  └──────────┬──────────┘
#             │
#          Port 80 → 8080
#             │
#  ┌─────────────────────┐
#  │ Target Group        │  ← Routes to Airflow instances
#  │ (Airflow)           │  ← Sticky sessions enabled
#  └──────────┬──────────┘
#             │
#    (Private subnet)
#             │
#  ┌─────────────────────┐
#  │ Airflow Instances   │  ← Running in private subnet
#  │ Port 8080           │  ← NOT accessible from internet
#  │ (2+ instances)      │  ← High availability across AZs
#  │ acme-dev-aps1-air-1 │
#  │ acme-dev-aps1-air-2 │
#  └─────────────────────┘
#
# ============================================================================
# 💡 KEY CONCEPTS (For Non-Terraform Developers)
# ============================================================================
#
# Variable (tfvars):
#   - File with parameters you want to change
#   - Like a config file (e.g., database host, password)
#   - You edit these files!
#
# Terraform Plan:
#   - Shows what WILL be created (like a preview)
#   - Run this first to see if it looks right
#   - Does NOT cost money
#
# Terraform Apply:
#   - Actually creates the infrastructure
#   - COSTS MONEY! Review plan first
#   - Takes 10 minutes
#
# Terraform Destroy:
#   - Deletes everything created by apply
#   - FREES UP MONEY! Run when done testing
#
# ============================================================================
# 📚 FOR MORE DETAILS
# ============================================================================
#
# Quick guide:              env/HOW_TO_USE.md
# Full documentation:       env/README.md
# All variables explained:  env/template.tfvars
# Environment descriptions: env/ENVIRONMENTS.md
# Create new environment:   env/SETUP_NEW_ENVIRONMENT.md
#
# ============================================================================
# ⚠️ IMPORTANT RULES (DON'T BREAK THESE!)
# ============================================================================
#
# ❌ NEVER edit .tf files directly (locals.tf, vpc.tf, alb.tf, etc)
#    → These contain the infrastructure definition
#    → Only Terraform experts should modify these
#
# ✅ ALWAYS edit files in env/ folder
#    → env/dev.tfvars, env/prod.tfvars, etc.
#    → These are your configuration files
#
# ❌ NEVER deploy prod with dev.tfvars
#    → They have different sizes and costs
#    → Use env/prod.tfvars for production
#
# ✅ ALWAYS run terraform plan before apply
#    → See what will be created
#    → Verify it looks right
#    → No cost, no risk
#
# ============================================================================
# 🎓 LEARNING PATH (5 minutes each)
# ============================================================================
#
# 1. Read env/HOW_TO_USE.md (30 seconds)
# 2. Read env/README.md (3 minutes)
# 3. Read env/ENVIRONMENTS.md (3 minutes)
# 4. Copy env/template.tfvars to env/my-env.tfvars (1 minute)
# 5. Edit env/my-env.tfvars with your values (2 minutes)
# 6. Run: terraform plan -var-file="env/my-env.tfvars" (2 minutes)
# 7. Run: terraform apply -var-file="env/my-env.tfvars" (10 minutes)
# 8. Celebrate! 🎉
#
# ============================================================================
#
# This file is intentionally minimal and read-only.
# Terraform automatically loads all .tf files in this directory.
# All configuration files are in the 'env/' folder.
#
# Happy Deploying! 🚀
