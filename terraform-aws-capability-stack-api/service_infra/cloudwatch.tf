resource "aws_cloudwatch_log_group" "service" {
  name              = "/aws/ecs/${local.name}"
  retention_in_days = 14
  tags              = local.tags
}