module "ecs_cluster" {
  source = "git@github.com:fortis-internal/terraform-aws-ecs-cluster.git?ref=v1.0.0"

  create         = true
  cluster_name   = "${local.name}-blue-green"
  environment    = var.environment
  enable_fargate = true
  tags           = local.default_tags
}

module "codebuild" {
  source = "git@github.com:fortis-internal/terraform-aws-codebuild.git?ref=v1.0.0"

  artifacts = {
    type = "NO_ARTIFACTS"
  }
  name                                  = format("%s-deployment", var.service)
  cache_type                            = "LOCAL"
  custom_service_role_iam_policy        = data.aws_iam_policy_document.codebuild.json
  buildspec                             = file("./files/buildspec.yaml")
  enable_custom_service_role_iam_policy = var.enable_custom_service_role_iam_policy
  environment                           = var.environment
  environment_variables = [
    {
      name  = "GITHUB_SSH_PRIVATE_KEY"
      type  = "PARAMETER_STORE"
      value = local.git_ssh_private_key_ssm
    },
    {
      name  = "GITHUB_REPO"
      type  = "PLAINTEXT"
      value = var.repo_name
    },
    {
      name  = "ENVIRONMENT"
      type  = "PLAINTEXT"
      value = var.environment
    },
    {
      name  = "ARTIFACT_BUCKET"
      type  = "PLAINTEXT"
      value = module.s3.bucket_id
    },
    {
      name  = "ECS_CLUSTER_NAME"
      type  = "PLAINTEXT"
      value = module.ecs_cluster.name
    },
    {
      name  = "TF_VAR_alb_production_traffic_listener_arn"
      type  = "PLAINTEXT"
      value = module.alb.listener_arns[0]
    },
    {
      name  = "TF_VAR_alb_sg_id"
      type  = "PLAINTEXT"
      value = module.alb_sg.this_security_group_id
    },
    {
      name  = "TF_VAR_vpc_id"
      type  = "PLAINTEXT"
      value = var.vpc_id
    },
    {
      name  = "TF_VAR_private_subnets"
      type  = "PLAINTEXT"
      value = jsonencode(var.private_subnets)
    },
    {
      name  = "TERRAFORM_STATE_BUCKET_NAME"
      type  = "PLAINTEXT"
      value = var.terraform_state_bucket_name
    },
    {
      name  = "TF_VAR_tags"
      type  = "PLAINTEXT"
      value = jsonencode(local.default_tags)
    },
    {
      name  = "SOURCE_BRANCH"
      type  = "PLAINTEXT"
      value = var.source_branch
    },
    {
      name  = "TF_VAR_atlantis_role_arn"
      type  = "PLAINTEXT"
      value = var.atlantis_role_arn
    },
    {
      name  = "TF_VAR_atlantis_artifacts_access_role_arn"
      type  = "PLAINTEXT"
      value = var.atlantis_artifacts_access_role_arn
    },
    {
      name  = "TF_STATE_ROLE_ARN"
      type  = "PLAINTEXT"
      value = var.atlantis_artifacts_access_role_arn
    },
    {
      name  = "TF_STATE_ACCOUNT_ID"
      type  = "PLAINTEXT"
      value = split(":", var.atlantis_artifacts_access_role_arn)[4]
    },
    {
      name  = "TF_VAR_region"
      type  = "PLAINTEXT"
      value = var.region
    },
    {
      name  = "TF_VAR_cluster_name"
      type  = "PLAINTEXT"
      value = module.ecs_cluster.name
    }
  ]
  iam_role_and_policy_prefix_name = var.service != "" ? format("%s-bg-deployment", var.service) : ""
  local_cache_modes               = ["LOCAL_SOURCE_CACHE"]
  source_type                     = "S3"
  source_location                 = format("%s/%s/%s/config.zip", module.s3.bucket_id, var.environment, var.service)
  vpc_config = {
    security_group_ids = [module.codebuild_sg.security_group_id]
    subnets            = var.private_subnets
    vpc_id             = var.vpc_id
  }
  tags = local.default_tags
}

module "codebuild_sg" {
  source             = "terraform-aws-modules/security-group/aws"
  version            = "~> 4.0.0"
  description        = "Security group for codebuild"
  egress_cidr_blocks = ["0.0.0.0/0"]
  egress_rules       = ["all-all"]
  name               = local.default_name
  vpc_id             = var.vpc_id
}