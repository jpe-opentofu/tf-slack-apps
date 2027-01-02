mock_provider "slackapp" {}

run "socket_agent_merges_bot_scopes_and_events" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    bot_scopes       = ["users:read", "channels:join"]
  }

  assert {
    condition = jsondecode(output.manifest_json).oauth_config.scopes.bot == [
      "app_mentions:read",
      "assistant:write",
      "channels:history",
      "channels:join",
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
    error_message = "The socket-agent preset and explicit bot scopes form a sorted union."
  }

  assert {
    condition = jsondecode(output.manifest_json).settings.event_subscriptions.bot_events == [
      "app_context_changed",
      "app_home_opened",
      "app_mention",
      "message.channels",
      "message.groups",
      "message.im",
      "reaction_added",
      "reaction_removed",
    ]
    error_message = "The socket-agent preset supplies its bot events."
  }

  assert {
    condition     = jsondecode(output.manifest_json).settings.interactivity.is_enabled && jsondecode(output.manifest_json).features.bot_user.always_online
    error_message = "A socket-agent app takes button clicks and shows as online."
  }
}

run "socket_agent_emits_default_agent_view" {
  command = plan

  variables {
    name             = "Example Agent"
    description      = "A helpful assistant."
    bot_display_name = "Example Agent"
  }

  assert {
    condition     = jsondecode(output.manifest_json).features.agent_view.agent_description == "A helpful assistant."
    error_message = "The socket-agent preset uses the app description for its agent view."
  }

  assert {
    condition     = length(jsondecode(output.manifest_json).features.agent_view.suggested_prompts) == 0
    error_message = "The socket-agent view has no suggested prompts."
  }
}

run "socket_agent_uses_app_name_for_empty_description" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
  }

  assert {
    condition     = jsondecode(output.manifest_json).features.agent_view.agent_description == "Example Agent"
    error_message = "The socket-agent preset uses the app name when its description is empty."
  }
}

run "notifier_sets_minimal_scope_without_events" {
  command = plan

  variables {
    name             = "Example Notifier"
    bot_display_name = "Example Notifier"
    preset           = "notifier"
  }

  assert {
    condition     = jsondecode(output.manifest_json).oauth_config.scopes.bot == ["chat:write"]
    error_message = "The notifier preset requests only chat:write."
  }

  assert {
    condition     = length(jsondecode(output.manifest_json).settings.event_subscriptions.bot_events) == 0
    error_message = "The notifier preset configures no bot events."
  }

  assert {
    condition     = !jsondecode(output.manifest_json).settings.interactivity.is_enabled && !jsondecode(output.manifest_json).features.bot_user.always_online
    error_message = "A notifier takes no clicks and does not show as online."
  }
}

run "unknown_preset_is_rejected" {
  command = plan

  variables {
    name             = "Example App"
    bot_display_name = "Example App"
    preset           = "bogus"
  }

  expect_failures = [var.preset]
}

run "empty_user_lists_and_commands_are_omitted" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
  }

  assert {
    condition     = !can(jsondecode(output.manifest_json).oauth_config.scopes.user) && !can(jsondecode(output.manifest_json).settings.event_subscriptions.user_events) && !can(jsondecode(output.manifest_json).features.slash_commands)
    error_message = "User scopes, user events and slash commands are left out, as Slack's export leaves them out."
  }
}

run "a_manifest_is_merged_over_the_preset" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    manifest = {
      display_information = { name = "Example Agent", background_color = "#000000" }
      settings            = { interactivity = { is_enabled = true } }
    }
  }

  assert {
    condition = (
      jsondecode(output.manifest_json).display_information == var.manifest.display_information &&
      jsondecode(output.manifest_json).settings.interactivity.is_enabled &&
      jsondecode(output.manifest_json).settings.socket_mode_enabled
    )
    error_message = "A given setting wins and the preset's other settings stay."
  }
}

run "a_manifest_given_as_json_text_is_merged" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    manifest         = "{\"settings\":{\"socket_mode_enabled\":false}}"
  }

  assert {
    condition     = !jsondecode(output.manifest_json).settings.socket_mode_enabled
    error_message = "A manifest given as JSON text must be merged like an object."
  }
}

run "a_null_setting_is_left_out" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    manifest         = { settings = { interactivity = null } }
  }

  assert {
    condition     = !contains(keys(jsondecode(output.manifest_json).settings), "interactivity")
    error_message = "A setting given as null must be left out of the manifest."
  }
}

run "a_manifest_that_is_not_an_object_is_refused" {
  command = plan

  variables {
    name             = "Example Agent"
    bot_display_name = "Example Agent"
    manifest         = "Example Agent"
  }

  expect_failures = [var.manifest]
}
