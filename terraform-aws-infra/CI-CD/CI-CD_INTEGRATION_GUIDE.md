# CI/CD Integration Guide

## Overview

This guide shows how to integrate the reusable Terraform infrastructure with popular CI/CD platforms. All templates use the same deployment scripts (`deploy.sh` and `deploy.ps1`), ensuring consistency across platforms.

---

## 🎯 Key Concept

All CI/CD pipelines follow the same pattern:

```
Input Parameters (env, region, project)
         ↓
Call deploy.sh with parameters
         ↓
Terraform executes (same code always)
         ↓
Infrastructure deployed
```

No platform-specific code. No duplicated logic. **One deployment mechanism.**

---

## 📋 Supported Platforms

1. **GitHub Actions** (Recommended for GitHub)
2. **GitLab CI** (Recommended for GitLab)
3. **Azure Pipelines** (Recommended for Azure/Microsoft environments)
4. **Jenkins** (Recommended for enterprise/on-prem)
5. **AWS CodePipeline/CodeBuild** (Recommended for AWS-native)

---

## 🚀 GitHub Actions

### Setup

1. Copy `.github/workflows/terraform-deploy.yml` to your repository:
   ```
   .github/workflows/terraform-deploy.yml
   ```

2. Create AWS IAM role for OIDC:
   ```bash
   # Store role ARN in GitHub secret: AWS_ROLE_TO_ASSUME
   ```

3. Configure repository secrets:
   - `AWS_ROLE_TO_ASSUME` - IAM role ARN

### Usage

1. **Go to Actions tab** in GitHub
2. **Select "Terraform Deploy"** workflow
3. **Click "Run workflow"**
4. **Fill in parameters:**
   - Environment: dev/stg/prod
   - Region: aws region
   - Project: project name
   - Action: init/plan/apply/destroy
   - VPC CIDR: (optional)

5. **Workflow automatically:**
   - Configures AWS credentials
   - Installs Terraform
   - Runs deploy.sh with your parameters
   - Collects and displays outputs

### Features

✅ Manual trigger with parameters  
✅ AWS OIDC authentication (no keys stored)  
✅ Automatic approval for prod deployments  
✅ Plan before apply  
✅ Auto-output display  

### Example Workflow

```
User clicks "Run workflow"
     ↓
Selects environment=prod, action=plan
     ↓
GitHub Actions runs: ./deploy.sh -e prod -a plan
     ↓
Shows plan output
     ↓
User reviews plan
     ↓
User manually triggers apply
     ↓
Approval gate (requires confirmation)
     ↓
Runs: ./deploy.sh -e prod -a apply
     ↓
Done!
```

---

## 🚀 GitLab CI

### Setup

1. Copy `.gitlab-ci.yml` to repository root:
   ```
   .gitlab-ci.yml
   ```

2. Configure GitLab CI/CD variables:
   - `AWS_ACCESS_KEY_ID` (or use OIDC)
   - `AWS_SECRET_ACCESS_KEY` (or use OIDC)
   - `AWS_DEFAULT_REGION` (optional)

3. (Optional) Configure OIDC instead of keys:
   ```
   Settings → CI/CD → Secrets → AWS credentials
   ```

### Usage

**Push to develop branch:**
```bash
git push origin develop
```
Automatically runs:
- ✅ Validate (on all pushes)
- ✅ Plan for dev (automatic)

**Manual trigger for staging/prod:**
1. Go to **CI/CD → Pipelines**
2. Find your pipeline
3. Click the manual job icon on `plan:staging` or `plan:production`
4. Job runs
5. Review plan
6. Click play icon on `apply:staging` or `apply:production`
7. Apply runs with approval

### Pipeline Structure

```
develop branch
    ↓
validate (auto)
    ↓
plan:dev (auto)
    ↓
apply:dev (manual)

main branch
    ↓
validate (auto)
    ↓
plan:staging (manual)
    ↓
apply:staging (manual with approval)
    ↓
plan:production (manual)
    ↓
apply:production (manual with approval)
```

### Features

✅ Environment-based branches  
✅ Auto-validate on all pushes  
✅ Manual triggers for staging/prod  
✅ Approval gates for prod  
✅ Automatic destroy jobs  

---

## 🚀 Azure Pipelines

### Setup

1. Copy `azure-pipelines.yml` to repository root:
   ```
   azure-pipelines.yml
   ```

2. Create service connection:
   - **Project Settings → Service Connections**
   - **New Service Connection → Azure Resource Manager**
   - Select workload identity federation (OIDC)

3. Create pipeline in Azure DevOps:
   - **Pipelines → New Pipeline**
   - **GitHub/Azure Repos** (select your repo)
   - **Existing Azure Pipelines YAML file**
   - **Select `/azure-pipelines.yml`**

4. Configure environment approvers:
   - **Environments → dev/stg/prod**
   - **Approvals and checks** (for prod)

### Usage

1. **Click "Run pipeline"** (or automatically on branch push)
2. **Select parameters:**
   - Environment: dev/stg/prod
   - Region: AWS region
   - Project: project name
   - Action: init/plan/apply/destroy
   - VPC CIDR: (optional)

3. **Pipeline runs:**
   - Validate stage (automatic)
   - Plan stage (automatic)
   - Apply stage (requires approval for prod)

### Features

✅ Matrix deployments (multiple environments)  
✅ Environment approval gates  
✅ Resource tracking per environment  
✅ OIDC authentication  
✅ Conditional stages  

### Multi-Environment Example

```
az pipelines run \
  --name "Terraform Deploy" \
  --branch main \
  --parameters environment=prod region=us-east-1 action=apply
```

---

## 🚀 Jenkins

### Setup

1. Copy `Jenkinsfile` to repository root:
   ```
   Jenkinsfile
   ```

2. Create Jenkins job:
   - **New Item → Pipeline**
   - **Definition:** Pipeline script from SCM
   - **SCM:** Git
   - **Repository URL:** Your repo
   - **Branch:** */main
   - **Script Path:** Jenkinsfile

3. Configure credentials:
   - **Manage Jenkins → Manage Credentials**
   - **Add AWS credentials** (access key/secret)

4. Install plugins:
   - Pipeline
   - Git
   - AWS Credentials
   - CloudBees Build Name Setter

### Usage

1. **Click "Build with Parameters"** in Jenkins job
2. **Fill in parameters:**
   - ENVIRONMENT: dev/stg/prod
   - REGION: AWS region
   - PROJECT: project name
   - ACTION: init/plan/apply/destroy
   - VPC_CIDR: (optional)

3. **Click "Build"**
4. Pipeline runs:
   - Display Configuration
   - Checkout code
   - Setup Terraform
   - Validate
   - Plan
   - Apply (requires manual approval for prod)
   - Output

### Features

✅ Parameterized builds  
✅ Approval gates  
✅ Build history  
✅ Integration with existing Jenkins ecosystem  
✅ Credential management  

### Jenkins Configuration as Code (JCasC)

```yaml
credentials:
  system:
    domainCredentials:
      - credentials:
          - aws:
              scope: GLOBAL
              id: "aws-terraform"
              accessKey: "${AWS_ACCESS_KEY_ID}"
              secretKey: "${AWS_SECRET_ACCESS_KEY}"

jobs:
  - script: >
      pipelineJob('Terraform-Deploy') {
        definition {
          cpsScm {
            scm {
              git {
                remote {
                  url('https://github.com/your-org/your-repo.git')
                }
                branch('*/main')
              }
            }
            scriptPath('Jenkinsfile')
          }
        }
      }
```

---

## 🚀 AWS CodePipeline + CodeBuild

### Setup

1. Copy `buildspec.yml` to repository root:
   ```
   buildspec.yml
   ```

2. Create CodeBuild project:
   - **CodeBuild → Create build project**
   - **Name:** terraform-deploy
   - **Source:** GitHub/CodeCommit
   - **Environment:** Managed image (Ubuntu)
   - **Runtime:** Standard
   - **Build spec:** Use a buildspec file

3. Create CodePipeline:
   - **CodePipeline → Create pipeline**
   - **Name:** terraform-deploy
   - **Source stage:** GitHub/CodeCommit
   - **Build stage:** CodeBuild (terraform-deploy)
   - **Deploy stage:** Manual approval (for prod)

4. Configure CodeBuild environment variables:
   - `ENVIRONMENT` - dev/stg/prod
   - `REGION` - AWS region
   - `PROJECT` - project name
   - `ACTION` - init/plan/apply
   - `VPC_CIDR` - VPC CIDR (optional)

5. Set IAM role for CodeBuild:
   - Attach `AWSCodeBuildAdminAccess`
   - Attach `AmazonEC2ContainerRegistryPowerUser`

### Usage

1. **Push to repository:**
   ```bash
   git push origin main
   ```

2. **CodePipeline automatically:**
   - Pulls code
   - Triggers CodeBuild job
   - Runs buildspec.yml
   - Executes deploy.sh

3. **Manual approval for prod:**
   - Pipeline pauses at approval stage
   - DevOps team reviews
   - Clicks "Approve" to proceed

### Features

✅ Automatic triggers on git push  
✅ Integration with AWS services  
✅ CloudWatch logs integration  
✅ Artifact management  
✅ Approval gates  

### Infrastructure as Code (CDK)

```python
from aws_cdk import (
    aws_codepipeline as codepipeline,
    aws_codebuild as codebuild,
    core,
)

class TerraformPipeline(core.Stack):
    def __init__(self, scope: core.Construct, id: str, **kwargs):
        super().__init__(scope, id, **kwargs)
        
        pipeline = codepipeline.Pipeline(
            self, "Pipeline",
            pipeline_name="terraform-deploy",
        )
        
        source_output = codepipeline.Artifact("SourceOutput")
        
        # Source stage
        pipeline.add_stage(
            stage_name="Source",
            actions=[
                codepipeline_actions.GitHubSourceAction(
                    oauth_token=core.SecretValue.secrets_manager("github-token"),
                    output=source_output,
                    owner="your-org",
                    repo="your-repo",
                    branch="main",
                    action_name="GitHub_Source",
                )
            ],
        )
        
        # Build stage
        pipeline.add_stage(
            stage_name="Build",
            actions=[
                codepipeline_actions.CodeBuildAction(
                    project=codebuild.PipelineProject(
                        self, "BuildProject",
                        build_spec=codebuild.BuildSpec.from_source_filename("buildspec.yml"),
                    ),
                    input=source_output,
                    action_name="BuildAndDeploy",
                )
            ],
        )
```

---

## 🔐 Security Best Practices

### Credentials

**✅ DO:**
- Use OIDC (GitHub/GitLab/Azure/AWS native support)
- Store secrets in CI/CD platform's secret manager
- Use temporary credentials with short TTL
- Use separate AWS account for CI/CD
- Enable MFA for manual approvals

**❌ DON'T:**
- Store AWS keys in repository
- Use long-lived credentials
- Share credentials across teams
- Commit buildspec/workflow files with secrets

### Approval Gates

**For Production:**
```yaml
# Require approval for prod changes
approvals:
  - type: manual
    required_approvers: terraform-admins
    timeout: 24h
```

**For Destroy:**
```yaml
# Extra confirmation for destroy
requires:
  - manual_approval
  - slack_notification
  - email_notification
```

### State Backend

Ensure S3 backend bucket is:
- ✅ Encrypted (SSE-S3 or KMS)
- ✅ Versioned (enable object lock)
- ✅ DynamoDB table locked
- ✅ IAM-restricted access
- ✅ Logging enabled

---

## 📊 Comparison Table

| Feature | GitHub | GitLab | Azure | Jenkins | CodeBuild |
|---------|--------|--------|-------|---------|-----------|
| **OIDC Auth** | ✅ | ✅ | ✅ | ⚠️ | ✅ |
| **Manual Trigger** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Approval Gates** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Matrix Deploy** | ✅ | ✅ | ✅ | ⚠️ | ⚠️ |
| **Cost** | Free | Free | Pay-per-job | Free/self-hosted | Pay-per-build |
| **Setup Complexity** | Easy | Medium | Medium | Complex | Medium |
| **Enterprise Ready** | Yes | Yes | Yes | Yes | Yes |
| **Recommended For** | GitHub repos | GitLab repos | Azure DevOps | Enterprise | AWS-native |

---

## 🔄 General Workflow (All Platforms)

```
1. Developer commits code
    ↓
2. CI/CD pipeline triggers (or manual trigger)
    ↓
3. Setup Terraform environment
    ↓
4. Call deploy.sh with parameters:
   ./deploy.sh -e prod -r us-east-1 -a plan
    ↓
5. Run terraform validate
    ↓
6. Run terraform plan
    ↓
7. Display plan output
    ↓
8. (If apply action) Require approval
    ↓
9. Run terraform apply
    ↓
10. Output infrastructure details
    ↓
11. Success! Infrastructure deployed
```

---

## 📝 Adding New Environment

**Same for all platforms - just add parameters:**

```bash
# Deploy to new environment
./deploy.sh -e dr -r eu-west-1 -p acme -a apply

# All CI/CD platforms automatically work with new env
# No config changes needed
# No separate pipelines needed
```

---

## ⚠️ Important Notes

### State Management

All CI/CD must use same backend:
```bash
# All CI/CD jobs use same state bucket
Backend: acme-tfstate-prod-aps1
DynamoDB: terraform-lock

# No separate state per CI/CD platform
# No state conflicts
```

### Concurrency

Prevent concurrent deployments:
```yaml
# Disable concurrent builds for same env
concurrent_builds: false
resource_locks:
  - env-specific-lock
```

### Secrets

Never commit:
```bash
❌ credentials.json
❌ .aws/
❌ terraform.tfstate
❌ *.tfvars (with secrets)
```

Always use:
```yaml
✅ CI/CD platform secrets
✅ AWS Secrets Manager
✅ HashiCorp Vault
```

---

## 🎓 Example Scenarios

### Scenario 1: Deploy Dev from Pull Request

```
Developer: git push to feature branch
     ↓
CI/CD: Automatically validate
     ↓
CI/CD: Plan to dev
     ↓
Pull Request: Shows plan in comments
     ↓
Merge approved
     ↓
CI/CD: Auto-apply to dev
```

### Scenario 2: Deploy Production Manually

```
DevOps: Click "Run Pipeline"
     ↓
Select: environment=prod, action=plan
     ↓
CI/CD: Shows plan output
     ↓
DevOps: Clicks "Run pipeline" again
     ↓
Select: environment=prod, action=apply
     ↓
Approval gate: Requires 2 approvals
     ↓
CI/CD: Applies when approved
     ↓
Success!
```

### Scenario 3: Scale to Multiple Regions

```
# Same pipeline, different parameters
./deploy.sh -e prod -r ap-south-1 -a apply
./deploy.sh -e prod -r us-east-1 -a apply
./deploy.sh -e prod -r eu-west-1 -a apply

# All from same deploy.sh
# All from same main.tf
# All from same CI/CD job
```

---

## 🚀 Quick Start by Platform

### GitHub Actions
```bash
1. Copy .github/workflows/terraform-deploy.yml
2. Set GitHub secret: AWS_ROLE_TO_ASSUME
3. Go to Actions tab → Run workflow
4. Done!
```

### GitLab CI
```bash
1. Copy .gitlab-ci.yml to root
2. Push to develop branch
3. Pipeline automatically runs
4. Done!
```

### Azure Pipelines
```bash
1. Copy azure-pipelines.yml to root
2. Create pipeline in Azure DevOps
3. Click "Run pipeline"
4. Done!
```

### Jenkins
```bash
1. Copy Jenkinsfile to root
2. Create Pipeline job
3. Click "Build with Parameters"
4. Done!
```

### AWS CodePipeline
```bash
1. Copy buildspec.yml to root
2. Create CodeBuild project
3. Create CodePipeline
4. Push code
5. Done!
```

---

## 📞 Troubleshooting

| Issue | Solution |
|-------|----------|
| **"Terraform not found"** | CI/CD must install terraform (all templates do this) |
| **"AWS credentials invalid"** | Check secret/environment variables configuration |
| **"S3 backend error"** | Backend bucket may not exist; run `./deploy.sh -a init` first |
| **"Permission denied on deploy.sh"** | Add `chmod +x ./deploy.sh` before execution |
| **"State lock timeout"** | Another deployment is running; wait or remove lock manually |

---

## 📚 Resources

- [Terraform CLI Docs](https://www.terraform.io/cli)
- [GitHub Actions Docs](https://docs.github.com/en/actions)
- [GitLab CI Docs](https://docs.gitlab.com/ee/ci/)
- [Azure Pipelines Docs](https://docs.microsoft.com/en-us/azure/devops/pipelines/)
- [Jenkins Docs](https://www.jenkins.io/doc/)
- [AWS CodePipeline Docs](https://docs.aws.amazon.com/codepipeline/)

---

## ✅ Summary

All CI/CD platforms are now **enterprise-ready**:
- ✅ Parameter-driven deployments
- ✅ Approval gates for production
- ✅ OIDC authentication
- ✅ Full logging and outputs
- ✅ Zero code duplication
- ✅ Same deploy.sh used everywhere

**Choose your platform. Everything else is the same.**

