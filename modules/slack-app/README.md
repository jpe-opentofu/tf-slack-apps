# Slack app module

Renders the manifest of one Slack app and applies it to the imported app. The caller configures the Slack provider.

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

Description: A complete app manifest, applied instead of the one built from the other inputs.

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
