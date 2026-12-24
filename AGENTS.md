# tf-slack-apps

Every Slack app as code, for the Terrakube workspace `slack-apps`.

- Apps are created in Slack first and imported by their `app_id`. Never let this root create one: Slack then returns credentials that land in state.
- The apps map and the app configuration token come from OpenBao at run time. Never commit an app id, a name or a token.
- Applies run in Terrakube, from a merged commit on `main`. CI never plans or applies with credentials.
