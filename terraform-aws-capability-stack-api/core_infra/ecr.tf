resource "aws_ecr_repository" "dev" {
  provider = aws.infrastructure
  count    = var.create_ecr ? 1 : 0

  name                 = "dev/${var.service}"
  image_tag_mutability = "MUTABLE"

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = data.aws_kms_key.ecr_encryption[count.index].arn
  }
  tags = local.default_tags
}

resource "aws_ecr_repository_policy" "dev" {
  provider = aws.infrastructure
  count    = var.create_ecr && (length(var.ecr_pull_accounts) != 0 || length(var.ecr_push_accounts) != 0) ? 1 : 0

  repository = aws_ecr_repository.dev[0].name
  policy     = data.aws_iam_policy_document.dev[0].json
}