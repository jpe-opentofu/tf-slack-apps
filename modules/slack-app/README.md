# Slack app module

Renders the manifest of one Slack app and applies it to the imported app. The caller configures the Slack provider.

## Installation

Call the module from a root that configures the Slack provider:

```hcl
module "slack_app" {
  source = "./modules/slack-app"

  name             = "Example Agent"
  bot_display_name = "Example Agent"
}
```

## Usage

The tests need no login:

```sh
tofu -chdir=modules/slack-app init -backend=false
tofu -chdir=modules/slack-app test
```

<!-- BEGIN_TF_DOCS -->
## Requirements

The following requirements are needed by this module:

- terraform (>= 1.8)

- slackapp (~> 0.5)

## Providers

The following providers are used by this module:

- slackapp (~> 0.5)

## Resources

The following resources are used by this module:

- [slackapp_application.this](https://registry.terraform.io/providers/yumemi-inc/slackapp/latest/docs/resources/application) (resource)

## Required Inputs

The following input variables are required:

### bot\_display\_name

Description: The Slack bot display name.

Type: `string`

### name

Description: The Slack app name.

Type: `string`

## Optional Inputs

The following input variables are optional (have default values):

### bot\_events

Description: The additional bot events.

Type: `list(string)`

Default: `[]`

### bot\_scopes

Description: The additional bot OAuth scopes.

Type: `list(string)`

Default: `[]`

### description

Description: The Slack app description.

Type: `string`

Default: `""`

### manifest

Description: Parts of the app manifest that differ from the preset, as an object or as JSON text. Each given setting replaces the preset's in its section.

Type: `any`

Default: `null`

### preset

Description: The scope and event preset: socket-agent or notifier.

Type: `string`

Default: `"socket-agent"`

## Outputs

The following outputs are exported:

### app\_id

Description: The Slack app ID.

### manifest\_json

Description: The rendered Slack app manifest JSON.
<!-- END_TF_DOCS -->
