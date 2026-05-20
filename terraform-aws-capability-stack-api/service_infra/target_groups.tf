resource "random_integer" "this" {
  min  = 100
  max  = 999
  seed = var.service_name
}

resource "random_pet" "this" {
  count = local.use_random_name ? 1 : 0

  keepers = {
    app_name = local.name
  }
}

resource "aws_lb_target_group" "this" {
  count = var.tg_count

  name             = "${coalesce(join("", random_pet.this[*].id), format("%s%s-tg", substr(local.name, 0, 3), random_integer.this.result))}-${count.index}"
  port             = local.tg_port
  protocol         = local.tg_proto
  protocol_version = local.tg_protocol_version
  vpc_id           = var.vpc_id
  target_type      = local.tg_target_type

  deregistration_delay = local.tg_deregdelay

  health_check {
    enabled             = true
    path                = local.tg_hc_path
    protocol            = local.tg_hc_proto
    port                = local.tg_hc_port
    healthy_threshold   = local.tg_hc_healthythreshold
    unhealthy_threshold = local.tg_hc_unhealthythreshold
    timeout             = local.tg_hc_timeout
    interval            = local.tg_hc_interval
    matcher             = "200-299"
  }

  dynamic "stickiness" {
    for_each = local.tg_stickiness ? [1] : []
    content {
      type            = "lb_cookie"
      cookie_duration = local.lb_cookie_duration
      enabled         = true
    }
  }

  tags = merge(local.tags, { Name = format("%s-%s-tg", local.name, count.index) })

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [name]
  }
}
