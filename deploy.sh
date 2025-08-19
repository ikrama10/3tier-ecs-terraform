#!/bin/bash

# Deployment script for 3-Tier ECS Application
set -e

echo "🚀 Starting deployment of 3-Tier ECS Application..."

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI is not installed. Please install it first."
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install it first."
    exit 1
fi

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform is not installed. Please install it first."
    exit 1
fi

# Get AWS Account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "📋 AWS Account ID: $AWS_ACCOUNT_ID"

# Set variables
PROJECT_NAME="3tier-ecs"
AWS_REGION="us-east-1"
DB_PASSWORD="YourSecurePassword123!"  # Change this in production

# Create terraform.tfvars file
echo "📝 Creating terraform.tfvars file..."
cat > terraform/terraform.tfvars << EOF
aws_region     = "$AWS_REGION"
project_name   = "$PROJECT_NAME"
aws_account_id = "$AWS_ACCOUNT_ID"
db_password    = "$DB_PASSWORD"
environment    = "dev"
EOF

echo "✅ terraform.tfvars created"

# Navigate to terraform directory
cd terraform

# Initialize Terraform
echo "🔧 Initializing Terraform..."
terraform init

# Plan the deployment
echo "📋 Planning Terraform deployment..."
terraform plan -out=tfplan

# Ask for confirmation
read -p "Do you want to proceed with the deployment? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Deployment cancelled."
    exit 1
fi

# Apply the deployment
echo "🚀 Applying Terraform deployment..."
terraform apply tfplan

# Get outputs
echo "📊 Deployment outputs:"
terraform output

# Navigate back to root
cd ..

# Build and push Docker images
echo "🐳 Building and pushing Docker images..."

# Build Flask app image
echo "🔨 Building Flask app image..."
docker build -t $PROJECT_NAME-flask-app ./app/flask_app

# Build DB client image
echo "🔨 Building DB client image..."
docker build -t $PROJECT_NAME-db-client ./app/db_client

# Get ECR login token
echo "🔐 Logging into ECR..."
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Tag images
docker tag $PROJECT_NAME-flask-app:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$PROJECT_NAME-flask-app:latest
docker tag $PROJECT_NAME-db-client:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$PROJECT_NAME-db-client:latest

# Push images
echo "📤 Pushing Flask app image to ECR..."
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$PROJECT_NAME-flask-app:latest

echo "📤 Pushing DB client image to ECR..."
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$PROJECT_NAME-db-client:latest

echo "✅ Deployment completed successfully!"
echo ""
echo "🌐 Application URL: $(cd terraform && terraform output -raw application_url)"
echo "🔍 Health Check URL: $(cd terraform && terraform output -raw health_check_url)"
echo ""
echo "📚 Next steps:"
echo "1. Wait for ECS services to be healthy (check AWS Console)"
echo "2. Test the application endpoints"
echo "3. Monitor CloudWatch logs for any issues"
