# Main Terraform configuration for 3-Tier ECS Application

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  project_name        = var.project_name
  vpc_cidr           = "10.0.0.0/16"
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets    = ["10.0.11.0/24", "10.0.12.0/24"]
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 2)
}

# RDS Module
module "rds" {
  source = "./modules/rds"

  project_name      = var.project_name
  subnet_ids        = module.vpc.private_subnet_ids
  security_group_id = module.vpc.rds_security_group_id
  db_name           = "appdb"
  db_username       = var.db_username
  db_password       = var.db_password
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  max_allocated_storage = 100
  backup_retention_period = 7
  deletion_protection = false

  depends_on = [module.vpc]
}

# ECS Module
module "ecs" {
  source = "./modules/ecs"

  project_name                    = var.project_name
  aws_region                     = var.aws_region
  vpc_id                         = module.vpc.vpc_id
  public_subnet_ids              = module.vpc.public_subnet_ids
  private_subnet_ids             = module.vpc.private_subnet_ids
  alb_security_group_id          = module.vpc.alb_security_group_id
  ecs_tasks_security_group_id    = module.vpc.ecs_tasks_security_group_id
  db_host                        = module.rds.db_hostname
  db_port                        = module.rds.db_port
  db_name                        = module.rds.db_name
  db_username                    = module.rds.db_username
  db_password                    = module.rds.db_password
  flask_app_image                = "${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.project_name}-flask-app:latest"
  db_client_image                = "${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.project_name}-db-client:latest"
  flask_app_cpu                  = 256
  flask_app_memory               = 512
  db_client_cpu                  = 256
  db_client_memory               = 512
  flask_app_desired_count        = 2
  db_client_desired_count        = 2

  depends_on = [module.vpc, module.rds]
}

# ECR Repository for Flask App
resource "aws_ecr_repository" "flask_app" {
  name                 = "${var.project_name}-flask-app"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "${var.project_name}-flask-app"
  }
}

# ECR Repository for DB Client
resource "aws_ecr_repository" "db_client" {
  name                 = "${var.project_name}-db-client"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "${var.project_name}-db-client"
  }
}

# ECR Lifecycle Policy for both repositories
resource "aws_ecr_lifecycle_policy" "flask_app" {
  repository = aws_ecr_repository.flask_app.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 5 images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["latest"]
          countType     = "imageCountMoreThan"
          countNumber   = 5
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

resource "aws_ecr_lifecycle_policy" "db_client" {
  repository = aws_ecr_repository.db_client.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 5 images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["latest"]
          countType     = "imageCountMoreThan"
          countNumber   = 5
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

# Set VPC and subnet variables for jump host
locals {
  vpc_id = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
}
