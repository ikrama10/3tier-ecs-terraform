variable "aws_region" { 
  default = "us-east-1" 
  description = "AWS region for deployment"
}

variable "project_name" { 
  default = "3tier-ecs" 
  description = "Name of the project"
}

variable "aws_account_id" {
  description = "AWS Account ID for ECR repositories"
  type        = string
}

variable "db_username" { 
  default = "dbadmin" 
  description = "Database username"
}

variable "db_password" { 
  default = "CHANGE_ME" 
  description = "Database password - change this in production and store in secrets manager"
  sensitive   = true
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type for RDS"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Allocated storage for RDS in GB"
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Maximum allocated storage for RDS in GB"
  type        = number
  default     = 100
}
