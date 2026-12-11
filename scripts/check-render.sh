#!/bin/sh
# Assert the intentional staging contract. A healthy Pod is not enough.
set -eu
if [ "$#" -ne 1 ] || [ ! -r "$1" ]; then
  printf '%s\n' 'Usage: ./scripts/check-render.sh <rendered-yaml-file>' >&2
  exit 2
fi
image=$(awk '/^[[:space:]]*image:/ {gsub(/"/, "", $2); print $2}' "$1")
profile=$(awk '
  /^[[:space:]]*- name: LAB_PROFILE$/ {line = NR + 1}
  NR == line && $1 == "value:" {gsub(/"/, "", $2); print $2}
' "$1")
failed=0
if [ "$image" != 'busybox:1.37.0' ]; then
  printf 'FAIL image: expected busybox:1.37.0, got %s\n' "${image:-<missing>}" >&2
  failed=1
fi
if [ "$profile" != 'staging' ]; then
  printf 'FAIL LAB_PROFILE: expected staging, got %s\n' "${profile:-<missing>}" >&2
  failed=1
fi
if [ "$failed" -eq 0 ]; then
  printf '%s\n' 'PASS staging contract: busybox:1.37.0, LAB_PROFILE=staging'
fi
exit "$failed"
