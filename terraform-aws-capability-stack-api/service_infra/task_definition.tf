resource "aws_ecs_task_definition" "this" {
  count = local.task_definition_override == "" ? 1 : 0

  family                   = local.family
  requires_compatibilities = [var.launch_type]
  network_mode             = var.network_mode
  cpu                      = local.task_cpu
  memory                   = local.task_memory
  execution_role_arn       = var.task_execution_role_arn != "" ? var.task_execution_role_arn : module.ecs_service.task_execution_role_arn
  task_role_arn            = module.ecs_service.task_execution_role_arn //"arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${local.name}-ecs-task-role"
  container_definitions    = local.container_definitions

  dynamic "volume" {
    for_each = local.efs_volumes
    content {
      name = volume.value.name
      efs_volume_configuration {
        file_system_id          = volume.value.file_system_id
        root_directory          = volume.value.root_directory
        transit_encryption      = volume.value.transit_encryption
        transit_encryption_port = volume.value.transit_encryption_port

        dynamic "authorization_config" {
          for_each = volume.value.authorization_config != null ? [volume.value.authorization_config] : []
          content {
            access_point_id = authorization_config.value.access_point_id
            iam             = authorization_config.value.iam
          }
        }
      }
    }
  }

  tags = local.tags
}
