#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Deploy Terraform infrastructure to AWS
.DESCRIPTION
    Deploy single infrastructure code with runtime parameters for environment and region
.PARAMETER Environment
    Environment name: dev, stg, prod, dr (default: dev)
.PARAMETER Region
    AWS region: ap-south-1, us-east-1, eu-west-1, etc. (default: ap-south-1)
.PARAMETER RegionCode
    Short region code: aps1, use1, euw1, etc. (default: auto-generated)
.PARAMETER VpcCidr
    VPC CIDR block (default: 10.0.0.0/16)
.PARAMETER Project
    Project name (default: acme)
.PARAMETER Action
    Action: init, validate, plan, apply, destroy, refresh, output (default: plan)
.PARAMETER BackendBucket
    S3 backend bucket name (default: {project}-tfstate-{env}-{region_code})
.EXAMPLE
    # Deploy to dev in ap-south-1 with default parameters
    .\deploy.ps1 -Action apply
    
    # Deploy to prod in us-east-1 with custom CIDR
    .\deploy.ps1 -Environment prod -Region us-east-1 -VpcCidr 10.1.0.0/16 -Action apply
    
    # Destroy infrastructure
    .\deploy.ps1 -Environment dev -Action destroy
#>

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('dev', 'stg', 'staging', 'prod', 'production', 'dr')]
    [string]$Environment = 'dev',
    
    [Parameter(Mandatory=$false)]
    [string]$Region = 'ap-south-1',
    
    [Parameter(Mandatory=$false)]
    [string]$RegionCode = '',
    
    [Parameter(Mandatory=$false)]
    [string]$VpcCidr = '10.0.0.0/16',
    
    [Parameter(Mandatory=$false)]
    [string]$Project = 'acme',
    
    [Parameter(Mandatory=$false)]
    [ValidateSet('init', 'validate', 'plan', 'apply', 'destroy', 'refresh', 'output')]
    [string]$Action = 'plan',
    
    [Parameter(Mandatory=$false)]
    [string]$BackendBucket = ''
)

# Normalize environment
$envMap = @{
    'stg' = 'stg'
    'staging' = 'stg'
    'prod' = 'prod'
    'production' = 'prod'
}

$env_normalized = if ($envMap.ContainsKey($Environment)) { $envMap[$Environment] } else { $Environment }

# Auto-generate region code if not provided
if (-not $RegionCode) {
    $regionCodeMap = @{
        'ap-south-1' = 'aps1'
        'us-east-1' = 'use1'
        'us-west-2' = 'usw2'
        'eu-west-1' = 'euw1'
        'eu-central-1' = 'euc1'
        'ap-southeast-1' = 'apse1'
        'ap-northeast-1' = 'apne1'
    }
    $RegionCode = if ($regionCodeMap.ContainsKey($Region)) { $regionCodeMap[$Region] } else { $Region.Substring(0, 4) }
}

# Generate backend bucket name if not provided
if (-not $BackendBucket) {
    $BackendBucket = "$Project-tfstate-$env_normalized-$RegionCode"
}

# Build terraform variables
$terraformVars = @(
    "-var=`"project_name=$Project`"",
    "-var=`"environment=$env_normalized`"",
    "-var=`"aws_region=$Region`"",
    "-var=`"region_short_code=$RegionCode`"",
    "-var=`"vpc_cidr_block=$VpcCidr`""
)

Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "Terraform Deployment - Single Infrastructure Code" -ForegroundColor Green
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 Configuration:" -ForegroundColor Yellow
Write-Host "   Project:       $Project"
Write-Host "   Environment:   $env_normalized"
Write-Host "   Region:        $Region ($RegionCode)"
Write-Host "   VPC CIDR:      $VpcCidr"
Write-Host "   Backend:       $BackendBucket"
Write-Host "   Action:        $Action"
Write-Host ""

switch ($Action) {
    'init' {
        Write-Host "→ Initializing Terraform..." -ForegroundColor Cyan
        Write-Host "   Backend bucket: $BackendBucket" -ForegroundColor Gray
        
        $backendConfig = @(
            "-backend-config=`"bucket=$BackendBucket`"",
            "-backend-config=`"key=terraform.tfstate`"",
            "-backend-config=`"region=$Region`"",
            "-backend-config=`"dynamodb_table=terraform-lock`"",
            "-backend-config=`"encrypt=true`""
        )
        
        terraform init $backendConfig
    }
    
    'validate' {
        Write-Host "→ Validating configuration..." -ForegroundColor Cyan
        terraform validate
    }
    
    'plan' {
        Write-Host "→ Creating deployment plan..." -ForegroundColor Cyan
        $planfile = "$Project-$env_normalized-$RegionCode-$(Get-Date -Format 'yyyyMMdd-HHmmss').tfplan"
        
        $command = "terraform plan -out=$planfile $($terraformVars -join ' ')"
        Write-Host "   Command: terraform plan -out=$planfile [variables]" -ForegroundColor Gray
        
        Invoke-Expression $command
        
        Write-Host ""
        Write-Host "✅ Plan saved to: $planfile" -ForegroundColor Green
    }
    
    'apply' {
        Write-Host "→ Planning changes..." -ForegroundColor Cyan
        $command = "terraform plan -out=apply.tfplan $($terraformVars -join ' ')"
        Invoke-Expression $command
        
        Write-Host ""
        Write-Host "⚠️  This will create/modify AWS resources in $Region ($env_normalized)" -ForegroundColor Yellow
        $response = Read-Host "Continue? (yes/no)"
        
        if ($response -eq 'yes') {
            Write-Host "→ Applying changes..." -ForegroundColor Cyan
            terraform apply apply.tfplan
            Write-Host ""
            Write-Host "✅ Infrastructure deployed successfully!" -ForegroundColor Green
        } else {
            Write-Host "❌ Apply cancelled." -ForegroundColor Red
        }
    }
    
    'destroy' {
        Write-Host "→ Planning destruction..." -ForegroundColor Cyan
        $command = "terraform plan -destroy -out=destroy.tfplan $($terraformVars -join ' ')"
        Invoke-Expression $command
        
        Write-Host ""
        Write-Host "⚠️  This will DELETE all infrastructure in $Region ($env_normalized)!" -ForegroundColor Red
        $response = Read-Host "Type 'destroy' to confirm"
        
        if ($response -eq 'destroy') {
            Write-Host "→ Destroying infrastructure..." -ForegroundColor Cyan
            terraform apply destroy.tfplan
            Write-Host ""
            Write-Host "✅ Infrastructure destroyed." -ForegroundColor Green
        } else {
            Write-Host "❌ Destroy cancelled." -ForegroundColor Red
        }
    }
    
    'refresh' {
        Write-Host "→ Refreshing state..." -ForegroundColor Cyan
        $command = "terraform refresh $($terraformVars -join ' ')"
        Invoke-Expression $command
    }
    
    'output' {
        Write-Host "→ Terraform Outputs:" -ForegroundColor Cyan
        Write-Host ""
        terraform output
    }
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
