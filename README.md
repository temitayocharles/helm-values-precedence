# Helm values precedence lab

Quartz Status is a fictional status page. Helm can render its staging deployment, and Kubernetes can report it healthy, while both the image tag and the application profile are wrong.

Your task is to fix the shared rendering command, prove that its generated manifest matches the staging contract, and document the evidence in one runbook. Do not edit the intended values or the contract test to make it pass.

Start with [RUNBOOK.md](RUNBOOK.md). The first half needs only Helm and a POSIX shell. An optional runtime check uses a disposable local k3d cluster and a public BusyBox image. No cloud account, credentials, or production cluster are needed.

- `chart/`: one Deployment and its defaults.
- `overlays/`: the intended staging values and a migration-era reference.
- `scripts/render.sh`: the manifest entry point, intentionally wrong at the starting revision.
- `scripts/check-render.sh`: the expected staging image and profile check.

Licence: [MIT](LICENSE).
