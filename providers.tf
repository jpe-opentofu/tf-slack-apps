terraform {
  required_version = ">= 1.11"

  required_providers {
    slackapp = {
      source  = "yumemi-inc/slackapp"
      version = "~> 0.5"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.10"
    }
  }

  # hostname and organization are intentionally omitted so no internal FQDN
  # or org login is committed to this public repo. OpenTofu reads them from
  # TF_CLOUD_HOSTNAME / TF_CLOUD_ORGANIZATION at run time.
  cloud {
    workspaces {
      name = "slack-apps"
    }
  }
}

provider "vault" {
  skip_child_token = true
}

# The provider configuration takes the token, so an ephemeral read keeps it out of state.
ephemeral "vault_kv_secret_v2" "slack_config" {
  mount = "secrets-external"
  name  = var.slack_config_token_kv_path
}

provider "slackapp" {
  app_configuration_token = ephemeral.vault_kv_secret_v2.slack_config.data.app_config_token
}
