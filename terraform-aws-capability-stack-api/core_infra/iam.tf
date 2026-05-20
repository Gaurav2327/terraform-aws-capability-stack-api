resource "aws_iam_role" "eventbridge_role" {
  name               = format("%s-deploy-trigger-eventbridge", local.default_name)
  assume_role_policy = data.aws_iam_policy_document.eventbridge_trust_identity.json

  tags = local.default_tags
}

resource "aws_iam_role_policy" "start_build_execution" {
  role   = aws_iam_role.eventbridge_role.name
  policy = data.aws_iam_policy_document.start_build_execution.json
}