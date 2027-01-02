locals {
  preset_bot_scopes = {
    socket-agent = [
      "app_mentions:read",
      "assistant:write",
      "channels:history",
      "channels:read",
      "chat:write",
      "files:read",
      "files:write",
      "groups:history",
      "groups:read",
      "im:history",
      "im:read",
      "im:write",
      "lists:read",
      "lists:write",
      "reactions:read",
      "reactions:write",
      "users:read",
    ]
    notifier = ["chat:write"]
  }

  preset_bot_events = {
    socket-agent = [
      "app_context_changed",
      "app_home_opened",
      "app_mention",
      "message.channels",
      "message.groups",
      "message.im",
      "reaction_added",
      "reaction_removed",
    ]
    notifier = []
  }

  # Slack's export leaves out empty descriptions, user scopes, user events and
  # commands, so emitting them would show as drift.
  manifest = {
    display_information = merge(
      { name = var.name },
      var.description == "" ? {} : { description = var.description },
    )

    features = merge(
      {
        bot_user = {
          display_name  = var.bot_display_name
          always_online = var.preset == "socket-agent"
        }
        app_home = {
          home_tab_enabled               = false
          messages_tab_enabled           = true
          messages_tab_read_only_enabled = false
        }
      },
      var.preset == "socket-agent" ? {
        agent_view = {
          agent_description = var.description == "" ? var.name : var.description
          suggested_prompts = []
        }
      } : {},
    )

    oauth_config = {
      scopes = {
        bot = sort(distinct(concat(local.preset_bot_scopes[var.preset], var.bot_scopes)))
      }
    }

    settings = {
      event_subscriptions = {
        bot_events = sort(distinct(concat(local.preset_bot_events[var.preset], var.bot_events)))
      }
      interactivity          = { is_enabled = var.preset == "socket-agent" }
      org_deploy_enabled     = false
      socket_mode_enabled    = true
      token_rotation_enabled = false
    }
  }

  given = try(jsondecode(var.manifest), var.manifest)
  # A setting given as null is left out, for an app whose export does not have it.
  sections      = { for section, value in local.manifest : section => { for key, setting in merge(value, try(local.given[section], {})) : key => setting if setting != null } }
  manifest_json = jsonencode(merge(local.given, local.sections))
}

resource "slackapp_application" "this" {
  manifest = local.manifest_json

  lifecycle {
    prevent_destroy = true
  }
}
