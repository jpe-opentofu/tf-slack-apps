mock_provider "slackapp" {}

mock_provider "vault" {}

run "an_entry_with_an_empty_app_id_is_refused" {
  command = plan

  override_data {
    target = data.vault_generic_secret.apps
    values = { data_json = "{\"example-agent\":{\"app_id\":\"\",\"name\":\"Example Agent\"}}" }
  }

  expect_failures = [data.vault_generic_secret.apps]
}
