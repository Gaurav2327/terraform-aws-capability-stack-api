variable "vpc_id" {
  type        = string
  description = "VPC ID where the resources will be created"
}

variable "region" {
  type        = string
  description = "AWS region where the resources will be created"
}

variable "service" {
  type        = string
  description = "The service domain"
}

variable "environment" {
  type        = string
  description = "The environment name"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "The tags to attach to the Resources"
}

variable "create_ecr" {
  description = "A flag to create ecr, should be true only for dev environment"
  type        = bool
  default     = false
}

variable "atlantis_role_arn" {
  type        = string
  description = "The ARN of the Atlantis role"
}

variable "atlantis_artifacts_access_role_arn" {
  type        = string
  description = "The ARN of the Atlantis role which has access to ECR account"
}

variable "ecr_pull_accounts" {
  description = "List of AWS account IDs allowed to pull the ECR image"
  type        = list(string)
  default     = []
}

variable "ecr_push_accounts" {
  description = "List of AWS account IDs allowed to push to the ECR repository"
  type        = list(string)
  default     = []
}

variable "deregistration_delay" {
  type        = string
  default     = "3h"
  description = "Time to wait from when a task is stopped until the Docker container is removed. The minimum duration is 1m; any value shorter than 1 minute is ignored.(eg. 10m, Valid time units are 's' 'm', and 'h'.)"
}

variable "enable_custom_service_role_iam_policy" {
  type        = bool
  description = "Enable the use of the custom policy to attach the codebuild project service role. Prevents the 'Terraform cannot predict how many instances will be created' error"
  default     = true
}

variable "private_subnets" {
  type        = list(string)
  description = "List of private subnets to use when deploying the tasks"
}

variable "enable_cross_zone_load_balancing" {
  type        = bool
  default     = false
  description = "Enable cross zone load balancing"
}

variable "enable_deletion_protection" {
  type        = bool
  default     = false
  description = "Enable deletion protection"
}

variable "alb_subnets" {
  type        = list(string)
  description = "List of subnets to use for the ALB"
}

variable "alb_access_logs_enabled" {
  type        = bool
  default     = false
  description = "Enable access logs for the ALB"
}

variable "alb_access_logs_bucket" {
  type        = string
  default     = "api-alb-logs-dev"
  description = "S3 bucket to store ALB access logs and connection logs. Must use AES256 encryption (AWS ALB limitation)."
}

variable "alb_access_logs_prefix" {
  type        = string
  default     = ""
  description = "S3 key prefix for ALB access logs and connection logs. Leave empty to store at bucket root."
}

variable "service_is_external" {
  type        = bool
  description = "Is the service external"
}

variable "alb_acm_domain_name" {
  type        = string
  description = "The domain name to fetch the ACM certificate"
}

variable "git_ssh_ssm_prefix" {
  default     = null
  description = "An override for the path prefix for the Git ssh key"
  type        = string
}

variable "terraform_state_bucket_name" {
  type        = string
  description = "Name of the terraform state bucket"
}

variable "repo_name" {
  type        = string
  description = "Name of the github repo to use"
}

variable "source_branch" {
  type        = string
  default     = "main"
  description = "Name of the github branch to use"
}