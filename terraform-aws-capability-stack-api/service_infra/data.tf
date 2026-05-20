data "terraform_remote_state" "core_infra" {
  count   = var.core_infra_state_key != null ? 1 : 0
  backend = "s3"
  config = merge(
    {
      bucket  = "fortis-terraform-centralized-state"
      key     = var.core_infra_state_key
      region  = "us-east-1"
      encrypt = true
    },
    var.atlantis_artifacts_access_role_arn != null ? { assume_role = { role_arn = var.atlantis_artifacts_access_role_arn, external_id = "atlantis-terraform" } } : {}
  )
}

data "aws_caller_identity" "current" {}

data "aws_lb_listener_rule" "this" {
  arn        = aws_alb_listener_rule.ecs.arn
  depends_on = [aws_alb_listener_rule.ecs]
}

locals {
  alb_production_traffic_listener_arn = var.alb_production_traffic_listener_arn != null ? var.alb_production_traffic_listener_arn : try(data.terraform_remote_state.core_infra[0].outputs.alb_listener_arn[0], null)
  alb_sg_id                           = var.alb_sg_id != null ? var.alb_sg_id : try(data.terraform_remote_state.core_infra[0].outputs.alb_sg, null)
  cluster_name                        = var.cluster_name != null ? var.cluster_name : try(data.terraform_remote_state.core_infra[0].outputs.cluster_name, null)
  artifacts_bucket                    = var.artifacts_bucket != null ? var.artifacts_bucket : try(format("fortis-%s-%s-api-artifacts", var.environment, var.service_name), null)
}

data "aws_kms_key" "cloudwatch_encryption" {
  key_id = "alias/cloudwatch"
}

data "aws_kms_key" "s3_encryption" {
  key_id = "alias/s3"
}

data "aws_kms_key" "ssm_encryption" {
  key_id = "alias/ssm"
}

data "aws_iam_policy_document" "codebuild" {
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
}
