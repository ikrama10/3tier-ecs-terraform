# Simple Docker Image Deployment Script
# This script builds and pushes images to ECR, with fallback options

param(
    [string]$DockerUsername = "",
    [string]$DockerToken = "",
    [string]$Region = "us-east-1",
    [string]$AccountId = "661013218434"
)

Write-Host "=== 3-Tier ECS Docker Image Deployment ===" -ForegroundColor Green

# Set variables
$Registry = "$AccountId.dkr.ecr.$Region.amazonaws.com"
$FlaskRepo = "$Registry/3tier-ecs-flask-app"
$DbClientRepo = "$Registry/3tier-ecs-db-client"

Write-Host "Registry: $Registry" -ForegroundColor Yellow
Write-Host "Flask Repo: $FlaskRepo" -ForegroundColor Yellow
Write-Host "DB Client Repo: $DbClientRepo" -ForegroundColor Yellow

# Method 1: Try AWS ECR login
Write-Host "`n=== Trying AWS ECR Login ===" -ForegroundColor Cyan
try {
    $token = aws ecr get-login-password --region $Region
    if ($token) {
        echo $token | docker login --username AWS --password-stdin $Registry
        Write-Host "ECR login successful!" -ForegroundColor Green
    } else {
        throw "No token received"
    }
} catch {
    Write-Host "ECR login failed: $($_.Exception.Message)" -ForegroundColor Red
    
    # Method 2: Try with provided credentials
    if ($DockerUsername -and $DockerToken) {
        Write-Host "`n=== Trying with provided credentials ===" -ForegroundColor Cyan
        try {
            docker login --username $DockerUsername --password $DockerToken $Registry
            Write-Host "Login with provided credentials successful!" -ForegroundColor Green
        } catch {
            Write-Host "Provided credentials failed: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    # Method 3: Skip login and try direct push
    Write-Host "`n=== Trying direct push (may fail if not logged in) ===" -ForegroundColor Cyan
}

# Build images
Write-Host "`n=== Building Docker Images ===" -ForegroundColor Cyan

# Build Flask app
Write-Host "Building Flask app..." -ForegroundColor Yellow
docker build -t 3tier-ecs-flask-app:latest app/flask_app
if ($LASTEXITCODE -ne 0) {
    Write-Host "Flask app build failed!" -ForegroundColor Red
    exit 1
}

# Build DB client
Write-Host "Building DB client..." -ForegroundColor Yellow
docker build -t 3tier-ecs-db-client:latest app/db_client
if ($LASTEXITCODE -ne 0) {
    Write-Host "DB client build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "Both images built successfully!" -ForegroundColor Green

# Tag and push images
Write-Host "`n=== Tagging and Pushing Images ===" -ForegroundColor Cyan

# Flask app
Write-Host "Tagging Flask app..." -ForegroundColor Yellow
docker tag 3tier-ecs-flask-app:latest "$FlaskRepo:latest"

Write-Host "Pushing Flask app..." -ForegroundColor Yellow
docker push "$FlaskRepo:latest"
if ($LASTEXITCODE -eq 0) {
    Write-Host "Flask app pushed successfully!" -ForegroundColor Green
} else {
    Write-Host "Flask app push failed - check login status" -ForegroundColor Red
}

# DB client
Write-Host "Tagging DB client..." -ForegroundColor Yellow
docker tag 3tier-ecs-db-client:latest "$DbClientRepo:latest"

Write-Host "Pushing DB client..." -ForegroundColor Yellow
docker push "$DbClientRepo:latest"
if ($LASTEXITCODE -eq 0) {
    Write-Host "DB client pushed successfully!" -ForegroundColor Green
} else {
    Write-Host "DB client push failed - check login status" -ForegroundColor Red
}

# Force ECS deployment
Write-Host "`n=== Forcing ECS Deployment ===" -ForegroundColor Cyan
try {
    $Cluster = terraform -chdir=terraform output -raw ecs_cluster_name
    $FlaskSvc = terraform -chdir=terraform output -raw flask_app_service_name
    $DbClientSvc = terraform -chdir=terraform output -raw db_client_service_name
    
    Write-Host "Updating Flask service..." -ForegroundColor Yellow
    aws ecs update-service --cluster $Cluster --service $FlaskSvc --force-new-deployment --region $Region
    
    Write-Host "Updating DB client service..." -ForegroundColor Yellow
    aws ecs update-service --cluster $Cluster --service $DbClientSvc --force-new-deployment --region $Region
    
    Write-Host "ECS services updated successfully!" -ForegroundColor Green
} catch {
    Write-Host "ECS update failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Deployment Complete ===" -ForegroundColor Green
Write-Host "Check your ALB URL in a few minutes:" -ForegroundColor Yellow
terraform -chdir=terraform output -raw application_url
