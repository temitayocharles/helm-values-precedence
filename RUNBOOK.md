# Runbook: Trace a Helm values override

## Goal

Make the staging manifest and optional local Pod use `busybox:1.37.0` and `LAB_PROFILE=staging`. A successful Helm command or Ready Pod is not sufficient proof.

## 1. Open and check the workspace

Open this repository folder in your editor. Open its terminal and verify you are in the repository root. You should see `README.md`, `chart/`, `overlays/` and `scripts/` when you run `ls`.

Run `helm version --short`, then `helm lint ./chart`. Lint checks the chart structure, not whether the deployment uses the intended environment values.

## 2. Capture the starting fault

```sh
mkdir -p .lab
./scripts/render.sh > .lab/before.yaml
./scripts/check-render.sh .lab/before.yaml
```

The check should fail for both the image and profile. In `before.yaml`, locate the Deployment's `image` and `LAB_PROFILE` fields. Compare each to `overlays/staging.yaml`. Write down what actually rendered.

- Before image: TODO
- Before profile: TODO
- Before check exit code: TODO (run `echo $?` immediately after the check)

## 3. Trace the source and make the smallest fix

Read the chart defaults, both overlay files, and the arguments passed by `scripts/render.sh`. Inspect the order in which those arguments are consumed. In a separate render command, try the staging overlay alone to isolate the unwanted input. Do not change any values file or the staging contract checker.

Edit only the shared render script so the staging path no longer receives the obsolete override. Explain which file used to win and why. Review `git diff` before continuing.

- Cause and one-line change: TODO

## 4. Prove the manifest changed

```sh
./scripts/render.sh > .lab/after.yaml
diff -u .lab/before.yaml .lab/after.yaml
./scripts/check-render.sh .lab/after.yaml
```

A `diff` exit code of 1 means the files differ. The last command must print `PASS` and exit 0. Verify that the intended difference is limited to image and profile.

- After image and profile: TODO
- After check exit code: TODO

## 5. Optional: check the exact manifest in a disposable local cluster

This adds runtime evidence, not a requirement for the render check. Use a running local Docker engine, k3d and kubectl. The first run may need to pull public lab images and is subject to registry limits. Do not use an existing cluster, Kubeconfig, account, or namespace. If your Docker daemon is not a local one, stop. Pick a unique short lab cluster name and an unused loopback port if the samples below are taken. Run `k3d cluster list` first and choose a fresh name. Use the same terminal throughout.

```sh
CLUSTER=quartz-helm-lab
API_PORT=26453
LAB_KUBECONFIG="$PWD/.lab/${CLUSTER}.kubeconfig"
k3d cluster create "$CLUSTER" --api-port "127.0.0.1:$API_PORT" \
  --no-lb --kubeconfig-update-default=false --kubeconfig-switch-context=false
(umask 077; k3d kubeconfig get "$CLUSTER" > "$LAB_KUBECONFIG")
kubectl --kubeconfig "$LAB_KUBECONFIG" config current-context
```

Continue only if creation succeeded and the last command prints `k3d-quartz-helm-lab` (or the k3d context for your unique name). Do not make that context your system default.

```sh
kubectl --kubeconfig "$LAB_KUBECONFIG" apply -f .lab/before.yaml
kubectl --kubeconfig "$LAB_KUBECONFIG" rollout status deployment/quartz-status --timeout=90s
kubectl --kubeconfig "$LAB_KUBECONFIG" get deployment quartz-status \
  -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
kubectl --kubeconfig "$LAB_KUBECONFIG" exec deployment/quartz-status -- printenv LAB_PROFILE
kubectl --kubeconfig "$LAB_KUBECONFIG" apply -f .lab/after.yaml
kubectl --kubeconfig "$LAB_KUBECONFIG" rollout status deployment/quartz-status --timeout=90s
POD=$(kubectl --kubeconfig "$LAB_KUBECONFIG" get pod \
  -l app.kubernetes.io/instance=quartz-status \
  -o go-template='{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}')
kubectl --kubeconfig "$LAB_KUBECONFIG" get pod "$POD" \
  -o jsonpath='{.spec.containers[0].image}{"\n"}'
kubectl --kubeconfig "$LAB_KUBECONFIG" exec "$POD" -- printenv LAB_PROFILE
```

The Pod selector excludes the old Pod while it is terminating. Both rollouts can be healthy. The repaired Pod must show the approved image and print `staging`.

- Before and after runtime image and profile: TODO

## 6. Clean up

Delete only the disposable cluster you created for this exercise, not an existing cluster. Keep the two local manifests only if useful; `.lab/` is ignored by Git.

```sh
k3d cluster delete "$CLUSTER"
rm -f -- "$LAB_KUBECONFIG"
```

## Troubleshooting

- The starting render fails before the contract check: verify Helm is installed and you are using the repository scripts.
- The before check passes: verify you are on the original starter revision, not a prior repair.
- The after check still fails: compare the actual two fields and inspect every values argument in the shared render command.
- A Pod cannot pull its image: inspect Pod events using the **lab** kubeconfig. If local registry access is unavailable, stop and report only the independently verified render result.
