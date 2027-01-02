# tf-slack-apps

OpenTofu root of the Slack apps, for the Terrakube workspace `slack-apps`. Each entry of the apps map in OpenBao is one app, declared through the
[`slack-app`](modules/slack-app/) module.

## Installation

Create the app in Slack, then add an entry to the apps map. The next run imports the app and applies its manifest.

```json
{
  "example-agent": {
    "app_id": "A0EXAMPLE01",
    "name": "Example Agent",
    "profile": "socket-agent"
  }
}
```

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `app_id` | `string` | Required | ID of the app in Slack. |
| `name` | `string` | Required | Slack app name. |
| `display_name` | `string` | `name` | Bot display name. |
| `description` | `string` | `""` | Slack app description. |
| `profile` | `string` | `"socket-agent"` | Preset of the module: `"socket-agent"` or `"notifier"`. |
| `extra_scopes` | `list(string)` | `[]` | Bot OAuth scopes on top of the profile. |
| `extra_events` | `list(string)` | `[]` | Bot events on top of the profile. |
| `manifest` | `any` | `null` | Parts of the manifest that differ from `profile`, merged over it by section. An object or JSON text. |

Set `manifest` to the `manifest` object in the response of Slack's `apps.manifest.export` to take over an app without changing it.
`app_id` and `name` stay required. OpenBao limits the strings of one request, so give a large manifest as JSON text.
A setting given as `null` is left out, for a profile setting the export does not have.

## Usage

Plans and applies run in the workspace. The module tests need no login:

```sh
tofu -chdir=modules/slack-app init -backend=false
tofu -chdir=modules/slack-app test
```

<!-- BEGIN_TF_DOCS -->
## Requirements

The following requirements are needed by this module:

- terraform (>= 1.11)

- slackapp (~> 0.5)

- vault (~> 5.10)

## Providers

The following providers are used by this module:

- vault (~> 5.10)

## Modules

The following Modules are called:

### apps

Source: ./modules/slack-app

Version:

## Resources

The following resources are used by this module:

- [vault_generic_secret.apps](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/data-sources/generic_secret) (data source)

## Optional Inputs

The following input variables are optional (have default values):

### slack\_apps\_kv\_path

Description: KV v2 path under the config mount with the apps map as its JSON payload. The README describes one entry.

Type: `string`

Default: `"slack/apps"`

### slack\_config\_token\_kv\_path

Description: KV v2 path under the secrets-external mount with the app configuration token, key app\_config\_token. Read ephemerally.

Type: `string`

Default: `"slack/workspace/config"`

## Outputs

The following outputs are exported:

### app\_ids

Description: The Slack app ID for each managed app slug.
<!-- END_TF_DOCS -->
