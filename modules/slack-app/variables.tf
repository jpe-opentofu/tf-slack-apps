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
  description = "A complete app manifest, applied instead of the one built from the other inputs."
  default     = null

  # A manifest given as JSON text would be encoded a second time.
  validation {
    condition     = var.manifest == null || can(var.manifest.display_information.name)
    error_message = "The manifest must be an object with display_information.name."
  }
}
