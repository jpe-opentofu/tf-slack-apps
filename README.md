# tf-slack-apps

This root manages every Slack app through the
[`slack-app`](modules/slack-app/) module, called once per entry
of the `apps` map (`for_each`). The Terrakube workspace is `slack-apps`.

## Inputs

The generated table is at the end of this page.

Each `apps` entry — and each entry of the OpenBao JSON payload, which decodes
to the same shape:

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `app_id` | `string` | Required | Slack app ID of the existing app, e.g. `A0EXAMPLE01`. |
| `name` | `string` | Required | Slack app name. |
| `display_name` | `string` | `null` | Bot display name; falls back to `name`. |
| `description` | `string` | `null` | Slack app description. |
| `profile` | `string` | `"socket-agent"` | Scope and event preset of the module: `"socket-agent"` or `"notifier"`. |
| `extra_scopes` | `list(string)` | `[]` | Additional bot OAuth scopes on top of the profile. |
| `extra_events` | `list(string)` | `[]` | Additional bot events on top of the profile. |
| `background_color` | `string` | `null` | Background colour of the app's card, e.g. `#2d4a3e`. |
| `slash_commands` | `list(object)` | `[]` | Commands of this app: `command`, `description`, `usage_hint`, `should_escape`. |

Every agent app uses `socket-agent`, so its rights, events and switches are the same. Only its names, texts, colour and
commands differ. Leave `extra_scopes` empty for an agent.

The committed [`apps.auto.tfvars.example`](apps.auto.tfvars.example) carries
two fictional entries documenting the override shape.

## Supplying values at run time

Both inputs are read from OpenBao at run time, like the sibling roots: the
hashicorp/vault provider is pinned alongside slackapp, and authentication
comes from the environment. The app configuration token is read through an
`ephemeral "vault_kv_secret_v2"` block so it never lands in state; the apps
map is read through a `data "vault_generic_secret"` block (skipped when the
`apps` override is set) whose `data_json` payload decodes directly to the apps
map; its keys feed `for_each`, so it cannot be an ephemeral read. The two KV paths are plain
(non-sensitive) variables, so they reach the remote run as ordinary
workspace variables.

## Adoption

Apps are created out of band; this root never creates one. The generated
`import` blocks cover every entry of the apps map, so the first apply adopts
each existing app by its `app_id` and later applies skip completed imports.
Importing avoids the module's create path, which stores the returned client
and signing credentials in state.

## Reference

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

## Required Inputs

No required inputs.

## Optional Inputs

The following input variables are optional (have default values):

### apps

Description: Optional override for the apps map from OpenBao, set by tests. Every app exists in Slack and is adopted by its app\_id.

Type:

```hcl
map(object({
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
```

Default: `null`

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
