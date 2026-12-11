#!/bin/sh
# Produce the exact manifest handed to the staging deploy step.
set -eu
ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
exec helm template quartz-status "$ROOT/chart" \
  -f "$ROOT/overlays/staging.yaml" \
  -f "$ROOT/overlays/legacy.yaml"
