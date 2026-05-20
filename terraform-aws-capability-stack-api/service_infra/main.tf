module "pipeline" {
  source = "git@github.com:fortis-internal/terraform-aws-ecs-blue-green-pipeline.git?ref=v1.0.5"

  enable_post_deploy_build                             = true
  post_deployment_build_custom_service_role_iam_policy = data.aws_iam_policy_document.codebuild.json
  buildspec                                            = file("./files/buildspec.yaml")
  cluster_name                                         = local.cluster_name
  deployment_config_name                               = local.deployment_config_name
  deployment_prep_environment_variables = [
    {
      name  = "ENVIRONMENT_NAME"
      type  = "PLAINTEXT"
      value = var.environment
    },
    {
      name  = "ROLE_ARN"
      type  = "PLAINTEXT"
      value = module.ecs_service.task_execution_role_arn
    },
    {
      name  = "TASK_ROLE_ARN"
      type  = "PLAINTEXT"
      value = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${local.name}-ecs-task-role"
    }
  ]
  enable_approval_action           = local.enable_approval_action
  environment                      = var.environment
  kms_encryption_key_arn           = data.aws_kms_key.s3_encryption.arn
  name                             = var.service_name
  prod_traffic_route_listener_arn  = [local.alb_production_traffic_listener_arn]
  run_test                         = false
  s3_pipeline_artifact_bucket_name = local.artifacts_bucket
  s3_pipeline_trigger_bucket_name  = local.artifacts_bucket
  s3_pipeline_trigger_object_key   = "triggers/${var.environment}/${var.service_name}/artifact.zip"
  service_name                     = module.ecs_service.service_name
  target_group_0_name              = aws_lb_target_group.this[0].name
  target_group_1_name              = aws_lb_target_group.this[1].name
  termination_wait_time_in_minutes = local.termination_wait_time_in_minutes
  test_traffic_route_listener_arn  = []

  vpc_config = {
    security_group_ids = [module.codebuild_sg.this_security_group_id]
    subnets            = jsondecode(var.private_subnets)
    vpc_id             = var.vpc_id
  }
}

module "ecs_service" {
  source = "git@github.com:fortis-internal/terraform-aws-codedeploy.git?ref=v1.0.0"

  add_autoscaling                    = local.add_autoscaling
  app_name                           = var.service_name
  capacity_provider_strategy         = local.capacity_provider_strategy
  create_iam_task_role_policy        = true
  deployment_maximum_percent         = local.deployment_maximum_percent
  deployment_minimum_healthy_percent = local.deployment_minimum_healthy_percent
  ecs_cluster_arn                    = "arn:aws:ecs:${var.region}:${data.aws_caller_identity.current.account_id}:cluster/${local.cluster_name}"
  ecs_cluster_name                   = local.cluster_name
  ecs_service_tags                   = local.ecs_service_tags
  ecs_task_role_prefix               = local.name
  enable_execute_command             = local.enable_execute_command
  environment                        = var.environment
  health_check_grace_period_seconds  = local.health_check_grace_period_seconds
  iam_task_role_policy               = file("files/additional_ecs_task_role_policies.json")
  launch_type                        = var.launch_type
  network_configuration = {
    security_groups = [
      module.service_sg.this_security_group_id,
    ]
    subnets = jsondecode(var.private_subnets)
  }
  predefined_metric_type   = local.predefined_metric_type
  scale_in_cooldown        = local.scale_in_cooldown
  scale_out_cooldown       = local.scale_out_cooldown
  service_max_size         = local.service_max_size
  service_min_size         = local.service_min_size
  tags                     = local.tags
  target_group_arns        = [local.active_target_group_arn, local.active_target_group_arn]
  target_value             = local.target_value
  task_definition_override = local.task_definition_arn
  traffic_container_name   = local.traffic_container_name
  traffic_container_port   = local.traffic_container_port
}

module "service_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 3.0"

  ingress_with_source_security_group_id = [
    {
      description              = "Allow Traffic from ALB"
      rule                     = local.ecs_service_ingress_rule
      source_security_group_id = local.alb_sg_id
    },
  ]

  description     = format("Security Group for the ECS service for %s.", local.name)
  egress_rules    = ["all-all"]
  name            = format("%s-%s-ecs-service", var.environment, local.name)
  tags            = local.tags
  use_name_prefix = false
  vpc_id          = var.vpc_id
}

module "codebuild_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 3.0"

  description        = "Security group for codebuild"
  egress_cidr_blocks = ["0.0.0.0/0"]
  egress_rules       = ["all-all"]
  name               = format("%s-%s", var.environment, local.name)
  tags               = local.tags
  vpc_id             = var.vpc_id
}