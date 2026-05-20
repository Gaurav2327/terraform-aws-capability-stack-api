resource "aws_cloudwatch_event_rule" "source_trigger" {
  name        = format("%s-service-deployment-codebuild-trigger", local.default_name)
  description = "S3 deploy config for codebuild trigger rule"
  tags        = local.default_tags

  event_pattern = jsonencode({
    source      = ["aws.s3"]
    detail-type = ["Object Created"]
    detail = {
      bucket = {
        name = [module.s3.bucket_id]
      }
      object = {
        key = ["${var.environment}/${var.service}/config.zip"]
      }
    }
  })
}

resource "aws_cloudwatch_event_target" "target_trigger" {
  rule      = aws_cloudwatch_event_rule.source_trigger.name
  target_id = format("%s-service-deployment-codebuild-trigger", local.default_name)
  arn       = module.codebuild.project_arn
  role_arn  = aws_iam_role.eventbridge_role.arn
}