output "alb_listener_arn" {
  description = "ARN(s) of the ALB HTTPS listener — consumed by service_infra remote state"
  value       = module.alb.listener_arns
}

output "cluster_id" {
  description = "The container service cluster ID."
  value       = module.ecs_cluster.id
}

output "cluster_name" {
  description = "ECS cluster name — consumed by service_infra remote state"
  value       = module.ecs_cluster.name
}

output "alb_sg" {
  description = "Security group ID of the ALB — consumed by service_infra remote state"
  value       = module.alb_sg.this_security_group_id
}

output "cluster_arn" {
  description = "ECS cluster ARN"
  value       = module.ecs_cluster.arn
}

output "s3_bucket_id" {
  description = "S3 artifact bucket name"
  value       = module.s3.bucket_id
}

output "s3_bucket_arn" {
  description = "S3 artifact bucket ARN"
  value       = module.s3.bucket_arn
}

output "ecr_repository_url" {
  description = "ECR repository URL (only in dev where create_ecr=true)"
  value       = var.create_ecr ? aws_ecr_repository.dev[0].repository_url : null
}

output "codebuild_project_name" {
  description = "Name of the CodeBuild deployment project"
  value       = module.codebuild.project_name
}

