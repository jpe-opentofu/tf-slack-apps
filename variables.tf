variable "slack_apps_kv_path" {
  type        = string
  default     = "slack/apps"
  description = "KV v2 path under the config mount with the apps map as its JSON payload. The README describes one entry."
}

variable "slack_config_token_kv_path" {
  type        = string
  default     = "slack/workspace/config"
  description = "KV v2 path under the secrets-external mount with the app configuration token, key app_config_token. Read ephemerally."
}
