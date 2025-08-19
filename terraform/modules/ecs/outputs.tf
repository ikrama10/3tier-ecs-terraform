output "ecs_cluster_id" {
  description = "ID of the ECS cluster"
  value       = aws_ecs_cluster.main.id
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.main.arn
}

output "flask_app_target_group_arn" {
  description = "ARN of the Flask app target group"
  value       = aws_lb_target_group.flask_app.arn
}

output "flask_app_service_name" {
  description = "Name of the Flask app ECS service"
  value       = aws_ecs_service.flask_app.name
}

output "db_client_service_name" {
  description = "Name of the DB client ECS service"
  value       = aws_ecs_service.db_client.name
}

output "service_discovery_namespace_id" {
  description = "ID of the service discovery namespace"
  value       = aws_service_discovery_private_dns_namespace.main.id
}

output "service_discovery_namespace_name" {
  description = "Name of the service discovery namespace"
  value       = aws_service_discovery_private_dns_namespace.main.name
}
