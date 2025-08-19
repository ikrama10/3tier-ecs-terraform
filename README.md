# 3-Tier ECS Application with Terraform

This project demonstrates a complete 3-tier application deployment on AWS using ECS (Elastic Container Service) and Terraform. The application follows a microservices architecture with proper separation of concerns.

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Frontend      │    │   Middle Tier   │    │   Database      │
│   (Flask App)   │◄──►│   (DB Client)   │◄──►│   (PostgreSQL)  │
│   Port: 5000    │    │   Port: 5001    │    │   Port: 5432    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   ALB           │    │   Private       │    │   Private       │
│   (Public)      │    │   Subnets       │    │   Subnets       │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### Tier 1: Frontend (Flask Application)
- **Technology**: Python Flask
- **Port**: 5000
- **Purpose**: Web interface and API endpoints
- **Deployment**: ECS Fargate with Application Load Balancer

### Tier 2: Middle Tier (Database Client)
- **Technology**: Python Flask with PostgreSQL adapter
- **Port**: 5001
- **Purpose**: Database operations and business logic
- **Deployment**: ECS Fargate (internal service)

### Tier 3: Database (PostgreSQL)
- **Technology**: Amazon RDS PostgreSQL
- **Port**: 5432
- **Purpose**: Data persistence
- **Deployment**: RDS instance in private subnets

## 🚀 Prerequisites

Before deploying this application, ensure you have the following installed:

- **AWS CLI** (configured with appropriate credentials)
- **Terraform** (version >= 1.2)
- **Docker** (for building and pushing images)
- **Python 3.9+** (for local development)

## 📁 Project Structure

```
3tier-ecs-terraform/
├── app/
│   ├── flask_app/           # Frontend Flask application
│   │   ├── app.py           # Main Flask application
│   │   ├── requirements.txt  # Python dependencies
│   │   └── Dockerfile       # Container configuration
│   └── db_client/           # Middle tier database client
│       ├── client.py        # Database client service
│       ├── requirements.txt  # Python dependencies
│       └── Dockerfile       # Container configuration
├── terraform/
│   ├── modules/             # Terraform modules
│   │   ├── vpc/            # VPC and networking
│   │   ├── rds/            # Database infrastructure
│   │   └── ecs/            # Container orchestration
│   ├── main.tf             # Main Terraform configuration
│   ├── variables.tf        # Variable definitions
│   ├── outputs.tf          # Output values
│   └── provider.tf         # AWS provider configuration
├── deploy.sh               # Deployment automation script
└── README.md               # This file
```

## 🔧 Configuration

### 1. Update Variables

Edit `terraform/terraform.tfvars` or create it using the deployment script:

```hcl
aws_region     = "us-east-1"
project_name   = "3tier-ecs"
aws_account_id = "YOUR_AWS_ACCOUNT_ID"
db_password    = "YOUR_SECURE_PASSWORD"
environment    = "dev"
```

### 2. Database Configuration

The application uses the following default database settings:
- **Database Name**: `appdb`
- **Username**: `dbadmin`
- **Instance Class**: `db.t3.micro`
- **Storage**: 20GB (auto-scaling up to 100GB)

## 🚀 Deployment

### Option 1: Automated Deployment (Recommended)

1. Make the deployment script executable:
   ```bash
   chmod +x deploy.sh
   ```

2. Run the deployment script:
   ```bash
   ./deploy.sh
   ```

The script will:
- Check prerequisites
- Create terraform.tfvars
- Initialize and apply Terraform
- Build and push Docker images
- Display deployment outputs

### Option 2: Manual Deployment

1. **Initialize Terraform**:
   ```bash
   cd terraform
   terraform init
   ```

2. **Plan the deployment**:
   ```bash
   terraform plan -out=tfplan
   ```

3. **Apply the configuration**:
   ```bash
   terraform apply tfplan
   ```

4. **Build and push Docker images**:
   ```bash
   # Build images
   docker build -t 3tier-ecs-flask-app ./app/flask_app
   docker build -t 3tier-ecs-db-client ./app/db_client
   
   # Login to ECR
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com
   
   # Tag and push
   docker tag 3tier-ecs-flask-app:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-flask-app:latest
   docker tag 3tier-ecs-db-client:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-db-client:latest
   
   docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-flask-app:latest
   docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/3tier-ecs-db-client:latest
   ```

## 🌐 Accessing the Application

After successful deployment, you can access:

- **Main Application**: `http://<ALB_DNS_NAME>/`
- **Health Check**: `http://<ALB_DNS_NAME>/health`
- **API Endpoints**: `http://<ALB_DNS_NAME>/api/data`

## 📊 Monitoring and Logs

### CloudWatch Logs
- **Flask App**: `/ecs/3tier-ecs-flask-app`
- **DB Client**: `/ecs/3tier-ecs-db-client`

### Health Checks
- **ALB Health Check**: `/health` endpoint
- **ECS Service Health**: Check AWS Console for service status

## 🔍 Testing the Application

### 1. Health Check
```bash
curl http://<ALB_DNS_NAME>/health
```

### 2. Get Data
```bash
curl http://<ALB_DNS_NAME>/api/data
```

### 3. Create Data
```bash
curl -X POST http://<ALB_DNS_NAME>/api/data \
  -H "Content-Type: application/json" \
  -d '{"name": "Test Item", "description": "Test Description"}'
```

## 🧹 Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy
```

**⚠️ Warning**: This will delete all AWS resources including the database. Ensure you have backups if needed.

## 🔒 Security Considerations

### Production Recommendations

1. **Database Password**: Store in AWS Secrets Manager
2. **VPC Configuration**: Use more restrictive security groups
3. **SSL/TLS**: Enable HTTPS on ALB
4. **Monitoring**: Enable CloudTrail and VPC Flow Logs
5. **Backup**: Configure automated RDS backups
6. **IAM**: Use least privilege access policies

### Current Security Features

- Private subnets for ECS tasks and RDS
- Security groups with minimal required access
- Encrypted RDS storage
- VPC isolation

## 🐛 Troubleshooting

### Common Issues

1. **ECS Tasks Not Starting**
   - Check CloudWatch logs
   - Verify ECR image exists and is accessible
   - Check security group configurations

2. **Database Connection Issues**
   - Verify RDS security group allows ECS tasks
   - Check database endpoint and credentials
   - Ensure VPC connectivity

3. **ALB Health Check Failures**
   - Verify Flask app health endpoint
   - Check ECS service is running
   - Review target group configuration

### Debug Commands

```bash
# Check ECS service status
aws ecs describe-services --cluster 3tier-ecs-cluster --services 3tier-ecs-flask-service

# Check RDS status
aws rds describe-db-instances --db-instance-identifier 3tier-ecs-db

# View CloudWatch logs
aws logs describe-log-groups --log-group-name-prefix "/ecs/3tier-ecs"
```

## 📚 Additional Resources

- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS RDS Documentation](https://docs.aws.amazon.com/rds/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Flask Documentation](https://flask.palletsprojects.com/)

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📄 License

This project is licensed under the MIT License.
