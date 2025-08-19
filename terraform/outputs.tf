# Outputs for 3-Tier ECS Application

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.db_endpoint
}

output "rds_port" {
  description = "RDS instance port"
  value       = module.rds.db_port
}

output "rds_database_name" {
  description = "RDS database name"
  value       = module.rds.db_name
}

output "ecs_cluster_id" {
  description = "ID of the ECS cluster"
  value       = module.ecs.ecs_cluster_id
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = module.ecs.ecs_cluster_name
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.ecs.alb_dns_name
}

output "flask_app_service_name" {
  description = "Name of the Flask app ECS service"
  value       = module.ecs.flask_app_service_name
}

output "db_client_service_name" {
  description = "Name of the DB client ECS service"
  value       = module.ecs.db_client_service_name
}

output "flask_app_ecr_repository_url" {
  description = "URL of the Flask app ECR repository"
  value       = aws_ecr_repository.flask_app.repository_url
}

output "db_client_ecr_repository_url" {
  description = "URL of the DB client ECR repository"
  value       = aws_ecr_repository.db_client.repository_url
}

output "application_url" {
  description = "URL to access the Flask application"
  value       = "http://${module.ecs.alb_dns_name}"
}

output "health_check_url" {
  description = "URL for health check endpoint"
  value       = "http://${module.ecs.alb_dns_name}/health"
}
