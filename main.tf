# A generic read: the apps map keys feed for_each, so it cannot come from an ephemeral read.
data "vault_generic_secret" "apps" {
  path = "config/${var.slack_apps_kv_path}"

  lifecycle {
    # OpenTofu skips an import with an empty ID and would create the app.
    postcondition {
      condition     = alltrue([for app in jsondecode(nonsensitive(self.data_json)) : can(regex("^A[A-Z0-9]+$", app.app_id))])
      error_message = "Every entry of the apps map needs the app_id of an app that exists in Slack."
    }
  }
}

locals {
  apps = jsondecode(nonsensitive(data.vault_generic_secret.apps.data_json))
}

module "apps" {
  source   = "./modules/slack-app"
  for_each = local.apps

  name             = each.value.name
  bot_display_name = coalesce(try(each.value.display_name, null), each.value.name)
  description      = try(each.value.description, null)
  preset           = try(each.value.profile, null)
  bot_scopes       = try(each.value.extra_scopes, null)
  bot_events       = try(each.value.extra_events, null)
  manifest         = try(each.value.manifest, null)
}

# Every app is imported, never created: the create path stores the app's
# client and signing credentials in state.
import {
  for_each = local.apps

  to = module.apps[each.key].slackapp_application.this
  id = each.value.app_id
}
