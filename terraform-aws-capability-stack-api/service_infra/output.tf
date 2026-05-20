output "active_target_group_arn" {
  value       = local.active_target_group_arn
  description = "ARN of the target group currently receiving traffic (weight 100)"
}

output "target_groups_with_weights" {
  value       = local.all_target_groups
  description = "All target groups from the listener rule with their current weights"
}