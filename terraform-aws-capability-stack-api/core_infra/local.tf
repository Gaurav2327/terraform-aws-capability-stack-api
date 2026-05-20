locals {
  name         = lower(var.service)
  default_name = lower(format("%s-%s", var.environment, var.service))
  default_tags = merge(
    var.tags,
    {
      Name        = local.default_name
      environment = var.environment
      terraform   = "true"
    }
  )
}

# Visibility specific locals
locals {
  is_internal             = (var.service_is_external ? false : true)
  git_ssh_private_key_ssm = "/api/github_ssh_token"
}