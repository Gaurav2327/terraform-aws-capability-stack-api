data "aws_vpc" "this" {
  id = var.vpc_id
}


data "aws_kms_key" "cloudwatch_encryption" {
  key_id = "alias/cloudwatch"
}

data "aws_kms_key" "ssm_encryption" {
  key_id = "alias/ssm"
}

data "aws_kms_key" "s3_encryption" {
  key_id = "alias/s3"
}

data "aws_kms_key" "ecr_encryption" {
  provider = aws.infrastructure
  count    = var.create_ecr ? 1 : 0

  key_id = "alias/ecr"
}

data "aws_acm_certificate" "this" {
  domain      = var.alb_acm_domain_name
  statuses    = ["ISSUED"]
  types       = ["AMAZON_ISSUED"]
  most_recent = true
}

data "aws_iam_policy_document" "dev" {
  count = var.create_ecr ? 1 : 0

  dynamic "statement" {
    for_each = length(var.ecr_pull_accounts) != 0 ? [""] : []
    content {
      sid    = "AllowECRPull"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = [for account_id in var.ecr_pull_accounts : format("arn:aws:iam::%s:root", account_id)]
      }

      actions = [
        "ecr:BatchCheckLayerAvailability",
        "ecr:BatchGetImage",
        "ecr:GetDownloadUrlForLayer"
      ]
    }
  }

  dynamic "statement" {
    for_each = length(var.ecr_push_accounts) != 0 ? [""] : []
    content {
      sid    = "AllowECRPush"
      effect = "Allow"
      principals {
        type        = "AWS"
        identifiers = [for account_id in var.ecr_push_accounts : format("arn:aws:iam::%s:root", account_id)]
      }

      actions = [
        "ecr:CompleteLayerUpload",
        "ecr:InitiateLayerUpload",
        "ecr:PutImage",
        "ecr:UploadLayerPart"
      ]
    }
  }
}

data "aws_iam_policy_document" "eventbridge_trust_identity" {
  statement {
    sid = "AssumeRole"

    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    effect = "Allow"
  }
}

data "aws_iam_policy_document" "start_build_execution" {
  statement {
    sid = "AllowCodebuildExecution"

    actions = [
      "codebuild:StartBuild",
    ]

    effect = "Allow"

    resources = [
      module.codebuild.project_arn
    ]
  }
}

data "aws_iam_policy_document" "codebuild" {
  statement {
    sid = "AllowServiceInfraDeploymentPermission"
    actions = [
      "ecs:*",
      "iam:*",
      "s3:*",
      "ecr:*",
      "cloudwatch:*",
      "logs:*",
      "events:*",
      "kms:*",
      "codebuild:*",
      "codedeploy:*",
      "codepipeline:*",
      "elasticloadbalancing:*",
      "ec2:*",
      "application-autoscaling:*",
      "secretsmanager:DescribeSecret",
      "secretsmanager:GetResourcePolicy"
    ]
    resources = ["*"]
  }
  statement {
    sid = "AllowSSMPermission"
    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters"
    ]
    resources = ["*"]
  }
  statement {
    sid = "AllowSourceKMSKeyPermission"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = [data.aws_kms_key.s3_encryption.arn, data.aws_kms_key.ssm_encryption.arn]
  }
  statement {
    sid = "AllowAssumeAtlantisRole"
    actions = [
      "sts:AssumeRole"
    ]
    resources = [
      var.atlantis_role_arn,
      var.atlantis_artifacts_access_role_arn
    ]
  }
}