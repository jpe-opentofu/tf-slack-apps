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

variable "apps" {
  description = "Optional override for the apps map from OpenBao, set by tests. Every app exists in Slack and is adopted by its app_id."
  type = map(object({
    app_id           = string
    name             = string
    display_name     = optional(string)
    description      = optional(string)
    profile          = optional(string, "socket-agent")
    extra_scopes     = optional(list(string), [])
    extra_events     = optional(list(string), [])
    background_color = optional(string)
    slash_commands = optional(list(object({
      command       = string
      description   = string
      usage_hint    = optional(string)
      should_escape = optional(bool, false)
    })), [])
  }))
  default = null

  validation {
    condition = var.apps == null || alltrue([
      for app in var.apps : contains(["socket-agent", "notifier"], app.profile)
    ])
    error_message = "profile must be \"socket-agent\" or \"notifier\"."
  }
}
