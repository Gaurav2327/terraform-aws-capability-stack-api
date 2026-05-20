variable "atlantis_role_arn" {
  description = "IAM role ARN for Atlantis to assume when managing resources in the target account"
  type        = string
}

variable "assume_role_arn" {
  type        = string
  default     = null
  description = "IAM role ARN to assume for AWS provider. Required when running via Atlantis."
}

variable "atlantis_artifacts_access_role_arn" {
  description = "IAM role ARN with access to the artifacts account"
  type        = string
}

variable "core_infra_state_key" {
  description = "S3 key for core_infra Terraform state (used for remote state lookups)"
  type        = string
  default     = null
}

variable "add_autoscaling" {
  description = "If true, creates an autoscaling target and target tracking policy for the defined cluster. Default is true"
  default     = true
  type        = bool
}

variable "alb_production_traffic_listener_arn" {
  description = "ARN of the listener used for production traffic"
  type        = string
  default     = null
}

variable "alb_sg_id" {
  type        = string
  description = "Id of the security groups used by the ecs service."
  default     = null
}

variable "artifacts_bucket" {
  description = "Bucket to store the artifacts"
  type        = string
}

variable "asg_attach" {
  description = "Attach ALB to ASG."
  default     = false
  type        = bool
}

variable "asg_id" {
  description = "ASG ID to attach ALB to."
  default     = ""
  type        = string
}

variable "service_name" {
  description = "Name to use when creating the resources"
  type        = string
}

variable "service_provider_strategy" {
  description = "Provide the service provider configuration for the ecs service"
  default     = []
  type = list(object({
    base              = number
    weight            = number
    capacity_provider = string
  }))
}

variable "cluster_name" {
  description = "ECS cluster name"
  type        = string
  default     = null
}

variable "container_definitions" {
  description = "JSON definition of container configuration"
  type        = string
  default     = ""
}

variable "deployment_config_name" {
  description = "The name of the deployment config strategy."
  type        = string
  default     = "CodeDeployDefault.ECSCanary10Percent5Minutes"
}

variable "deployment_maximum_percent" {
  description = "Maximum acceptable percentage of healthy nodes during a deployment"
  default     = 200
  type        = number
}

variable "deployment_minimum_healthy_percent" {
  description = "Minimum acceptable percentage of healthy nodes during a deployment"
  default     = 100
  type        = number
}

variable "ecs_service_ingress_rule" {
  type        = string
  default     = "https-443-tcp"
  description = "Ingress rule for the ECS service security group."
}

variable "ecs_service_tags" {
  default     = {}
  description = "Additional tags to the ecs service"
  type        = map(string)
}

variable "efs_volumes" {
  description = "List of EFS volume configurations"
  type = list(object({
    name                    = string
    file_system_id          = string
    root_directory          = string
    transit_encryption      = optional(string, "ENABLED")
    transit_encryption_port = optional(number)
    authorization_config = optional(object({
      access_point_id = string
      iam             = string
    }))
  }))
  default = []
}

variable "enable_approval_action" {
  type        = bool
  default     = false
  description = "A boolean to enable/disable approval action part of the pipeline"
}

variable "enable_execute_command" {
  description = "Allows for SSM sessions"
  type        = bool
  default     = true
}

variable "environment" {
  type        = string
  description = "Name of the environment"
}

variable "health_check_grace_period_seconds" {
  description = "Amount of time in seconds that the health check can fail without causing a deployment failure"
  default     = 300
  type        = number
}

variable "launch_type" {
  description = "Launch type on which to run your service. The valid values are EC2, FARGATE, and EXTERNAL. Defaults to EC2"
  type        = string
  default     = "FARGATE"
}

variable "lb_cookie_duration" {
  description = "Duration for the stickiness cookie"
  type        = number
  default     = 86400
}

variable "network_mode" {
  description = "The Docker networking mode to use for the containers"
  type        = string
  default     = "awsvpc"
}

variable "predefined_metric_type" {
  description = "Predefined AWS Metric to track for target tracking"
  default     = "ECSServiceAverageCPUUtilization"
  type        = string
}

variable "private_subnets" {
  type        = string
  description = "jsonencoded list of private subnets used to create resources"
}

variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS Deployment region"
}

variable "scale_in_cooldown" {
  description = "Scale in cool down in seconds for ECS service"
  default     = 300
  type        = number
}

variable "scale_out_cooldown" {
  description = "Scale out cool down in seconds for ECS service"
  default     = 60
  type        = number
}

variable "service_max_size" {
  description = "Maximum service size (number of tasks)"
  default     = 1
  type        = number
}

variable "service_min_size" {
  description = "Minimum service size (number of tasks)"
  default     = 1
  type        = number
}

variable "tags" {
  description = "tags to the resource"
  type        = string
}

variable "target_value" {
  description = "Metric value for target tracking policy"
  default     = 60
  type        = number
}

variable "task_cpu" {
  description = "The number of CPU units to reserve for the task"
  type        = string
  default     = "1024"
}

variable "task_definition_override" {
  description = "Provide the ARN of an existing Task Definition to override the default one."
  default     = ""
  type        = string
}

variable "task_memory" {
  description = "The amount of memory (in MiB) used by the task"
  type        = string
  default     = "2048"
}

variable "termination_wait_time_in_minutes" {
  type        = number
  default     = 0
  description = "Time to wait for the ECS task to drain from the load balancer before terminating the task"
}

variable "task_execution_role_arn" {
  type        = string
  default     = ""
  description = "ARN of the IAM execution role for the ECS task definition. Required when task_definition_override is not set."
}

variable "task_role_arn" {
  type        = string
  default     = ""
  description = "ARN of the IAM task role for the ECS task definition. If not set, falls back to task_execution_role_arn."
}

variable "tg_count" {
  description = "Number of target groups"
  type        = number
  default     = 2
}

variable "tg_deregdelay" {
  description = "Deregistration delay for the target groups"
  type        = number
  default     = 300
}

variable "tg_hc_healthythreshold" {
  description = "Healthy threshold count for health check"
  type        = number
  default     = 2
}

variable "tg_hc_interval" {
  description = "Interval in seconds for health check"
  type        = number
  default     = 30
}

variable "tg_hc_path" {
  description = "Health check paths for the target groups"
  type        = string
  default     = "/health"
}

variable "tg_hc_port" {
  description = "Health check ports for the target groups"
  type        = string
  default     = "443"
}

variable "tg_hc_proto" {
  description = "Health check protocols for the target groups"
  type        = string
  default     = "HTTPS"
}

variable "tg_hc_timeout" {
  description = "Timeout in seconds for health check"
  type        = number
  default     = 5
}

variable "tg_hc_unhealthythreshold" {
  description = "Unhealthy threshold count for health check"
  type        = number
  default     = 2
}

variable "tg_port" {
  description = "Ports for the target groups"
  type        = number
  default     = 443
}

variable "tg_proto" {
  description = "Protocol for the target groups"
  type        = string
  default     = "HTTPS"
}

variable "tg_protocol_version" {
  description = "Protocol version for the target groups"
  type        = string
  default     = "HTTP1"
}

variable "tg_stickiness" {
  description = "Enable stickiness for the target groups"
  type        = bool
  default     = false
}

variable "tg_target_type" {
  description = "Target type of the target group (e.g., 'ip', 'instance')"
  type        = string
  default     = "ip"
}

variable "traffic_container_name" {
  description = "Name of the traffic container"
  default     = "api"
  type        = string
}

variable "traffic_container_port" {
  description = "Port used in the traffic container"
  default     = 443
  type        = number
}

variable "use_random_name" {
  description = "Flag to determine if a random name should be used for the target group"
  type        = bool
  default     = false
}

variable "vpc_id" {
  type        = string
  description = "Id of the VPC to use when deploying the resources"
}

variable "unhealthy_host_alarm_threshold" {
  type        = number
  default     = 1
  description = "Threshold for unhealthy host count before triggering alarm (alarm triggers when count > threshold)"
}

variable "unhealthy_host_alarm_evaluation_periods" {
  type        = number
  default     = 5
  description = "Number of consecutive evaluation periods before alarming"
}

variable "unhealthy_host_alarm_period" {
  type        = number
  default     = 60
  description = "Period in seconds for unhealthy host alarm evaluation"
}

variable "unhealthy_host_alarm_datapoints_to_alarm" {
  type        = number
  default     = 3
  description = "Number of datapoints that must be breaching to trigger the alarm"
}