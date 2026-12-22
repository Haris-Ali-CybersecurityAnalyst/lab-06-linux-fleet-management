#!/usr/bin/env bash
# Report configuration drift without changing any server.
# Exit status: 0 = no drift, 1 = drift found, 2 = the check itself failed.
# Usage: scripts/check_drift.sh [extra ansible-playbook options]
set -uo pipefail
cd "$(dirname "$0")/../ansible" || exit 2

log=$(mktemp)
trap 'rm -f "$log"' EXIT
if ! ansible-playbook site.yml --check --diff "$@" | tee "$log"; then
  echo "Drift check failed. Treat the result as unknown." >&2
  exit 2
fi
if grep -Eq 'changed=[1-9]' "$log"; then
  echo "Drift found. Review the diff, then run: ansible-playbook site.yml"
  exit 1
fi
echo "No drift."
