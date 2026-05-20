module "alb_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 3.0"

  name                = local.default_name
  description         = "Security group for ALB"
  vpc_id              = var.vpc_id
  egress_rules        = ["all-all"]
  egress_cidr_blocks  = ["0.0.0.0/0"]
  ingress_cidr_blocks = [data.aws_vpc.this.cidr_block]
  ingress_rules       = ["https-443-tcp"]
}

resource "random_integer" "this" {
  min  = 100
  max  = 999
  seed = local.name
}

module "alb" {
  source = "git@github.com:fortis-internal/terraform-aws-alb.git?ref=v1.0.0"

  app_name                         = format("%s%s-ae-alb", substr(local.name, 0, 3), random_integer.this.result)
  environment                      = var.environment
  is_internal                      = local.is_internal
  enable_cross_zone_load_balancing = true
  enable_deletion_protection       = false
  lb_subnets                       = var.alb_subnets
  security_groups                  = [module.alb_sg.this_security_group_id]
  vpc_id                           = var.vpc_id
  lb_listener_port                 = [443]
  lb_listener_proto                = ["HTTPS"]
  lb_listener_certificate          = [data.aws_acm_certificate.this.arn]
  ssl_policy                       = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  tg_port                          = [443]
  tg_proto                         = ["HTTPS"]
  tg_target_type                   = "ip"
  tg_hc_path                       = ["/v2/public/ping?developer-id=olu32fkt"]
  tg_hc_port                       = ["traffic-port"]
  tg_hc_proto                      = ["HTTPS"]
  tg_hc_interval                   = 5
  tg_hc_timeout                    = 2
  tg_hc_healthy_threshold          = 2
  tg_hc_unhealthy_threshold        = 5
  tg_hc_matcher                    = "200"
  access_logs_enabled              = true
  access_logs_bucket               = var.alb_access_logs_bucket
  access_logs_prefix               = var.alb_access_logs_prefix

  tags = local.default_tags
}


resource "aws_lb_listener_rule" "health_check" {
  listener_arn = module.alb.listener_arns[0] # HTTPS listener
  action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "HEALTHY"
      status_code  = "200"
    }
  }

  condition {
    path_pattern {
      values = ["/alb-health"]
    }
  }

  tags = local.default_tags
}