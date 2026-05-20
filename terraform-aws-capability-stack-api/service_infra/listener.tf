resource "aws_alb_listener_rule" "ecs" {
  listener_arn = local.alb_production_traffic_listener_arn

  action {
    type = "forward"
    forward {
      target_group {
        arn    = aws_lb_target_group.this[0].arn
        weight = 100
      }
      target_group {
        arn    = aws_lb_target_group.this[1].arn
        weight = 0
      }
    }
  }

  condition {
    path_pattern {
      values = local.path_patterns
    }
  }

  lifecycle {
    ignore_changes = [action]
  }

  tags = merge(local.tags, { Name = local.name })
}