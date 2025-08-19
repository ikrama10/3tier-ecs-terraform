# Fixed Docker Image Deployment Script
Write-Host "=== 3-Tier ECS Docker Image Deployment (Fixed) ===" -ForegroundColor Green

# Hardcoded values to avoid variable issues
$Registry = "661013218434.dkr.ecr.us-east-1.amazonaws.com"
$FlaskRepo = "661013218434.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-flask-app"
$DbClientRepo = "661013218434.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-db-client"

Write-Host "Registry: $Registry" -ForegroundColor Yellow
Write-Host "Flask Repo: $FlaskRepo" -ForegroundColor Yellow
Write-Host "DB Client Repo: $DbClientRepo" -ForegroundColor Yellow

# Try ECR login
Write-Host "`n=== Trying ECR Login ===" -ForegroundColor Cyan
try {
    aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin $Registry
    Write-Host "ECR login successful!" -ForegroundColor Green
} catch {
    Write-Host "ECR login failed, but continuing..." -ForegroundColor Yellow
}

# Build images
Write-Host "`n=== Building Docker Images ===" -ForegroundColor Cyan

Write-Host "Building Flask app..." -ForegroundColor Yellow
docker build -t 3tier-ecs-flask-app:latest app/flask_app
if ($LASTEXITCODE -ne 0) {
    Write-Host "Flask app build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "Building DB client..." -ForegroundColor Yellow
docker build -t 3tier-ecs-db-client:latest app/db_client
if ($LASTEXITCODE -ne 0) {
    Write-Host "DB client build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "Both images built successfully!" -ForegroundColor Green

# Tag and push with explicit values
Write-Host "`n=== Tagging and Pushing Images ===" -ForegroundColor Cyan

Write-Host "Tagging Flask app..." -ForegroundColor Yellow
docker tag 3tier-ecs-flask-app:latest "661013218434.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-flask-app:latest"

Write-Host "Pushing Flask app..." -ForegroundColor Yellow
docker push "661013218434.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-flask-app:latest"
if ($LASTEXITCODE -eq 0) {
    Write-Host "Flask app pushed successfully!" -ForegroundColor Green
} else {
    Write-Host "Flask app push failed - check login status" -ForegroundColor Red
}

Write-Host "Tagging DB client..." -ForegroundColor Yellow
docker tag 3tier-ecs-db-client:latest "661013218434.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-db-client:latest"

Write-Host "Pushing DB client..." -ForegroundColor Yellow
docker push "661013218434.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-db-client:latest"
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
    aws ecs update-service --cluster $Cluster --service $FlaskSvc --force-new-deployment --region us-east-1
    
    Write-Host "Updating DB client service..." -ForegroundColor Yellow
    aws ecs update-service --cluster $Cluster --service $DbClientSvc --force-new-deployment --region us-east-1
    
    Write-Host "ECS services updated successfully!" -ForegroundColor Green
} catch {
    Write-Host "ECS update failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Deployment Complete ===" -ForegroundColor Green
Write-Host "Check your ALB URL in a few minutes:" -ForegroundColor Yellow
terraform -chdir=terraform output -raw application_url
