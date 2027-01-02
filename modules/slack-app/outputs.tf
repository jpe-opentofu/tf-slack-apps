output "app_id" {
  description = "The Slack app ID."
  value       = slackapp_application.this.id
}

output "manifest_json" {
  description = "The rendered Slack app manifest JSON."
  value       = jsonencode(local.manifest)
}
