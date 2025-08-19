# PowerShell Deployment script for 3-Tier ECS Application

Write-Host "🚀 Starting deployment of 3-Tier ECS Application..." -ForegroundColor Green

# Check if AWS CLI is installed
try {
    $awsVersion = aws --version 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "AWS CLI not found"
    }
    Write-Host "✅ AWS CLI found: $awsVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ AWS CLI is not installed. Please install it first." -ForegroundColor Red
    exit 1
}

# Check if Docker is installed
try {
    $dockerVersion = docker --version 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "Docker not found"
    }
    Write-Host "✅ Docker found: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker is not installed. Please install it first." -ForegroundColor Red
    exit 1
}

# Check if Terraform is installed
try {
    $terraformVersion = terraform --version 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "Terraform not found"
    }
    Write-Host "✅ Terraform found: $terraformVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Terraform is not installed. Please install it first." -ForegroundColor Red
    exit 1
}

# Get AWS Account ID
Write-Host "📋 Getting AWS Account ID..." -ForegroundColor Yellow
try {
    $AWS_ACCOUNT_ID = aws sts get-caller-identity --query Account --output text 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to get AWS Account ID"
    }
    Write-Host "✅ AWS Account ID: $AWS_ACCOUNT_ID" -ForegroundColor Green
} catch {
    Write-Host "❌ Failed to get AWS Account ID. Please check your AWS credentials." -ForegroundColor Red
    exit 1
}

# Set variables
$PROJECT_NAME = "3tier-ecs"
$AWS_REGION = "us-east-1"
$DB_PASSWORD = "YourSecurePassword123!"  # Change this in production

# Create terraform.tfvars file
Write-Host "📝 Creating terraform.tfvars file..." -ForegroundColor Yellow
$tfvarsContent = @"
aws_region     = "$AWS_REGION"
project_name   = "$PROJECT_NAME"
aws_account_id = "$AWS_ACCOUNT_ID"
db_password    = "$DB_PASSWORD"
environment    = "dev"
"@

$tfvarsContent | Out-File -FilePath "terraform\terraform.tfvars" -Encoding UTF8
Write-Host "✅ terraform.tfvars created" -ForegroundColor Green

# Navigate to terraform directory
Set-Location terraform

# Initialize Terraform
Write-Host "🔧 Initializing Terraform..." -ForegroundColor Yellow
terraform init
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Terraform initialization failed" -ForegroundColor Red
    exit 1
}

# Plan the deployment
Write-Host "📋 Planning Terraform deployment..." -ForegroundColor Yellow
terraform plan -out=tfplan
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Terraform plan failed" -ForegroundColor Red
    exit 1
}

# Ask for confirmation
$confirmation = Read-Host "Do you want to proceed with the deployment? (y/N)"
if ($confirmation -ne "y" -and $confirmation -ne "Y") {
    Write-Host "❌ Deployment cancelled." -ForegroundColor Yellow
    exit 1
}

# Apply the deployment
Write-Host "🚀 Applying Terraform deployment..." -ForegroundColor Yellow
terraform apply tfplan
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Terraform apply failed" -ForegroundColor Red
    exit 1
}

# Get outputs
Write-Host "📊 Deployment outputs:" -ForegroundColor Green
terraform output

# Navigate back to root
Set-Location ..

# Build and push Docker images
Write-Host "🐳 Building and pushing Docker images..." -ForegroundColor Yellow

# Build Flask app image
Write-Host "🔨 Building Flask app image..." -ForegroundColor Yellow
docker build -t $PROJECT_NAME-flask-app ./app/flask_app
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Flask app image build failed" -ForegroundColor Red
    exit 1
}

# Build DB client image
Write-Host "🔨 Building DB client image..." -ForegroundColor Yellow
docker build -t $PROJECT_NAME-db-client ./app/db_client
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ DB client image build failed" -ForegroundColor Red
    exit 1
}

# Get ECR login token
Write-Host "🔐 Logging into ECR..." -ForegroundColor Yellow
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ ECR login failed" -ForegroundColor Red
    exit 1
}

# Tag images
docker tag $PROJECT_NAME-flask-app:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$PROJECT_NAME-flask-app:latest
docker tag $PROJECT_NAME-db-client:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$PROJECT_NAME-db-client:latest

# Push images
Write-Host "📤 Pushing Flask app image to ECR..." -ForegroundColor Yellow
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$PROJECT_NAME-flask-app:latest
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Flask app image push failed" -ForegroundColor Red
    exit 1
}

Write-Host "📤 Pushing DB client image to ECR..." -ForegroundColor Yellow
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$PROJECT_NAME-db-client:latest
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ DB client image push failed" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Deployment completed successfully!" -ForegroundColor Green

# Get application URL
Set-Location terraform
$appUrl = terraform output -raw application_url 2>$null
$healthUrl = terraform output -raw health_check_url 2>$null
Set-Location ..

Write-Host ""
Write-Host "🌐 Application URL: $appUrl" -ForegroundColor Cyan
Write-Host "🔍 Health Check URL: $healthUrl" -ForegroundColor Cyan
Write-Host ""
Write-Host "📚 Next steps:" -ForegroundColor Yellow
Write-Host "1. Wait for ECS services to be healthy (check AWS Console)" -ForegroundColor White
Write-Host "2. Test the application endpoints" -ForegroundColor White
Write-Host "3. Monitor CloudWatch logs for any issues" -ForegroundColor White
Write-Host ""
Write-Host "🧪 To test the application, run:" -ForegroundColor Yellow
Write-Host "python test_app.py $appUrl" -ForegroundColor White
