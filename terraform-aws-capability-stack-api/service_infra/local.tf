locals {
  name                = var.service_name
  task_definition_arn = local.task_definition_override != "" ? local.task_definition_override : aws_ecs_task_definition.this[0].arn
}

locals {
  config  = try(jsondecode(file("${path.module}/../deployconfig.json")), {})
  taskdef = try(jsondecode(file("${path.module}/../taskdef.json")), {})

  add_autoscaling = lookup(local.config, "add_autoscaling", var.add_autoscaling)
  asg_attach      = lookup(local.config, "asg_attach", var.asg_attach)
  asg_id          = lookup(local.config, "asg_id", var.asg_id)
  # capability_domain                        = try(local.config["capability_domain"], "")
  capacity_provider_strategy               = try([for s in local.config["capacity_provider_strategy"] : { base = s.base, weight = s.weight, capacity_provider = s.capacity_provider }], var.service_provider_strategy)
  container_definitions                    = try(jsonencode(local.taskdef["containerDefinitions"]), var.container_definitions)
  cors_origins                             = try(local.config["cors_origins"][var.environment], "")
  deployment_config_name                   = lookup(local.config, "deployment_config_name", var.deployment_config_name)
  deployment_maximum_percent               = lookup(local.config, "deployment_maximum_percent", var.deployment_maximum_percent)
  deployment_minimum_healthy_percent       = lookup(local.config, "deployment_minimum_healthy_percent", var.deployment_minimum_healthy_percent)
  efs_volumes                              = lookup(local.config, "efs_volumes", var.efs_volumes)
  ecs_service_ingress_rule                 = lookup(local.config, "ecs_service_ingress_rule", var.ecs_service_ingress_rule)
  ecs_service_tags                         = lookup(local.config, "ecs_service_tags", var.ecs_service_tags)
  enable_approval_action                   = lookup(local.config, "enable_approval_action", var.enable_approval_action)
  enable_execute_command                   = lookup(local.config, "enable_execute_command", var.enable_execute_command)
  family                                   = lookup(local.taskdef, "family", local.name)
  health_check_grace_period_seconds        = lookup(local.config, "health_check_grace_period_seconds", var.health_check_grace_period_seconds)
  unhealthy_host_alarm_threshold           = lookup(local.config, "unhealthy_host_alarm_threshold", var.unhealthy_host_alarm_threshold)
  unhealthy_host_alarm_evaluation_periods  = lookup(local.config, "unhealthy_host_alarm_evaluation_periods", var.unhealthy_host_alarm_evaluation_periods)
  unhealthy_host_alarm_period              = lookup(local.config, "unhealthy_host_alarm_period", var.unhealthy_host_alarm_period)
  unhealthy_host_alarm_datapoints_to_alarm = lookup(local.config, "unhealthy_host_alarm_datapoints_to_alarm", var.unhealthy_host_alarm_datapoints_to_alarm)
  lb_cookie_duration                       = lookup(local.config, "lb_cookie_duration", var.lb_cookie_duration)
  path_patterns                            = try([format("%s/*", split("?", local.config["tg_hc_path"])[0]), split("?", local.config["tg_hc_path"])[0]], [format("%s/*", split("?", var.tg_hc_path)[0]), split("?", var.tg_hc_path)[0]])
  predefined_metric_type                   = lookup(local.config, "predefined_metric_type", var.predefined_metric_type)
  scale_in_cooldown                        = lookup(local.config, "scale_in_cooldown", var.scale_in_cooldown)
  scale_out_cooldown                       = lookup(local.config, "scale_out_cooldown", var.scale_out_cooldown)
  service_max_size                         = lookup(local.config, "service_max_size", var.service_max_size)
  service_min_size                         = lookup(local.config, "service_min_size", var.service_min_size)
  tags                                     = lookup(local.config, "tags", jsondecode(var.tags))
  target_value                             = lookup(local.config, "target_value", var.target_value)
  task_cpu                                 = lookup(local.taskdef, "cpu", var.task_cpu)
  task_definition_override                 = lookup(local.config, "task_definition_override", var.task_definition_override)
  task_memory                              = lookup(local.taskdef, "memory", var.task_memory)
  termination_wait_time_in_minutes         = lookup(local.config, "termination_wait_time_in_minutes", var.termination_wait_time_in_minutes)
  tg_count                                 = lookup(local.config, "tg_count", var.tg_count)
  tg_deregdelay                            = lookup(local.config, "tg_deregdelay", var.tg_deregdelay)
  tg_hc_healthythreshold                   = lookup(local.config, "tg_hc_healthythreshold", var.tg_hc_healthythreshold)
  tg_hc_interval                           = lookup(local.config, "tg_hc_interval", var.tg_hc_interval)
  tg_hc_path                               = lookup(local.config, "tg_hc_path", var.tg_hc_path)
  tg_hc_port                               = try(tostring(local.taskdef["containerDefinitions"][0]["portMappings"][0]["containerPort"]), var.tg_hc_port)
  tg_hc_proto                              = var.tg_hc_proto
  tg_hc_timeout                            = lookup(local.config, "tg_hc_timeout", var.tg_hc_timeout)
  tg_hc_unhealthythreshold                 = lookup(local.config, "tg_hc_unhealthythreshold", var.tg_hc_unhealthythreshold)
  tg_port                                  = try(tostring(local.taskdef["containerDefinitions"][0]["portMappings"][0]["containerPort"]), var.tg_port)
  tg_proto                                 = var.tg_proto
  tg_protocol_version                      = lookup(local.config, "tg_protocol_version", var.tg_protocol_version)
  tg_stickiness                            = lookup(local.config, "tg_stickiness", var.tg_stickiness)
  tg_target_type                           = lookup(local.config, "tg_target_type", var.tg_target_type)
  traffic_container_name                   = try(local.taskdef["containerDefinitions"][0]["name"], var.traffic_container_name)
  traffic_container_port                   = try(local.taskdef["containerDefinitions"][0]["portMappings"][0]["containerPort"], var.traffic_container_port)
  use_random_name                          = lookup(local.config, "use_random_name", var.use_random_name)
}

# Dynamic target group selection to prevent CodeDeploy traffic routing mismatch
# After blue-green deployment, traffic may be on TG0 or TG1
# This ensures Terraform uses the currently active target group
locals {
  # Get all target groups from the listener rule dynamically
  # Accounts for CodeDeploy traffic routing changes
  # Fallback to [] for initial run when resource doesn't exist yet
  all_target_groups = try(
    flatten([
      for a in data.aws_lb_listener_rule.this.action : [
        for f in a.forward : f.target_group
      ]
    ]),
    []
  )

  # Get the target group with the highest weight
  # Sorts by ARN to ensure deterministic selection when weights are equal (e.g. 50/50)
  # Fallback to TG-0 on initial run
  active_target_group_arn = try(
    sort([
      for tg in local.all_target_groups : tg.arn
      if tg.weight == max([for t in local.all_target_groups : t.weight]...)
    ])[0],
    aws_lb_target_group.this[0].arn
  )

  # The other target group — the one that did NOT receive traffic in the last
  # CodeDeploy shift. Used for the weight=0 slot in listener rules so they
  # mirror the primary ECS rule's blue/green forwarding.
  inactive_target_group_arn = one(setsubtract(
    [aws_lb_target_group.this[0].arn, aws_lb_target_group.this[1].arn],
    [local.active_target_group_arn]
  ))
}