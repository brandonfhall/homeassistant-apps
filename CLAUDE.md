# Claude — homeassistant-apps

Home Assistant apps for the Hall Knight homelab. Home Assistant reads this repo
as an app store: `repository.yaml` at the root, one folder per app. Anything on
`main` is offered to the box as an install or update.

## Rules

- **Public repo.** No secrets, internal hostnames or IP addresses.
- **Wrap the official image**, pinned as `:vX.Y.Z@sha256:…` so Dependabot can
  bump both. Don't add scripts or packages the app can run without.
- **Least access.** Protection mode stays on: no `docker_api`, `host_pid` or
  `full_access`. Request a permission only when a metric or feature needs it,
  and say why in a comment beside it.
- **No `image:` key** in `config.yaml`. Home Assistant builds the Dockerfile on
  the host, so there is no published image to protect.
- **Every change to an app bumps its `version`** and adds a `CHANGELOG.md`
  entry. Home Assistant only offers an update when `version` changes, and
  Dependabot PRs don't bump it.
- Third-party actions are pinned to a commit SHA with the release in a comment;
  GitHub's own `actions/*` stay on major tags.
- **No scar tissue** in docs or comments: write how things work and why, not
  what changed. Git history is the change log.

## Validate

```sh
./prometheus_node_exporter/test.sh
./smartctl_exporter/test.sh
```

Both need Docker and curl. CI runs them with `shellcheck` and the Home Assistant app
linter. None of these run the app inside Home Assistant.
