variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ID of the ALB security group"
  type        = string
}

variable "ecs_tasks_security_group_id" {
  description = "ID of the ECS tasks security group"
  type        = string
}

variable "db_host" {
  description = "Database host"
  type        = string
}

variable "db_port" {
  description = "Database port"
  type        = string
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_username" {
  description = "Database username"
  type        = string
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "flask_app_image" {
  description = "Docker image for Flask app"
  type        = string
}

variable "db_client_image" {
  description = "Docker image for DB client"
  type        = string
}

variable "flask_app_cpu" {
  description = "CPU units for Flask app task"
  type        = number
  default     = 256
}

variable "flask_app_memory" {
  description = "Memory for Flask app task (MiB)"
  type        = number
  default     = 512
}

variable "db_client_cpu" {
  description = "CPU units for DB client task"
  type        = number
  default     = 256
}

variable "db_client_memory" {
  description = "Memory for DB client task (MiB)"
  type        = number
  default     = 512
}

variable "flask_app_desired_count" {
  description = "Desired count for Flask app service"
  type        = number
  default     = 2
}

variable "db_client_desired_count" {
  description = "Desired count for DB client service"
  type        = number
  default     = 2
}
