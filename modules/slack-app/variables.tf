variable "name" {
  type        = string
  description = "The Slack app name."
}

variable "description" {
  type        = string
  description = "The Slack app description."
  default     = ""
  nullable    = false
}

variable "bot_display_name" {
  type        = string
  description = "The Slack bot display name."
}

variable "preset" {
  type        = string
  description = "The scope and event preset: socket-agent or notifier."
  default     = "socket-agent"
  nullable    = false

  validation {
    condition     = contains(["socket-agent", "notifier"], var.preset)
    error_message = "preset must be \"socket-agent\" or \"notifier\"."
  }
}

variable "bot_scopes" {
  type        = list(string)
  description = "The additional bot OAuth scopes."
  default     = []
  nullable    = false
}

variable "bot_events" {
  type        = list(string)
  description = "The additional bot events."
  default     = []
  nullable    = false
}

variable "manifest" {
  type        = any
  description = "Parts of the app manifest that differ from the preset, as an object or as JSON text. Each given setting replaces the preset's in its section."
  default     = null

  validation {
    condition     = var.manifest == null || can(keys(try(jsondecode(var.manifest), var.manifest)))
    error_message = "The manifest must be an object, or an object as JSON text."
  }
}
