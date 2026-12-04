#!/usr/bin/env bash
set -uo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TUTORIAL_MODULES=(
  cgmes
  csv-exporter
  csv-importer
  downscaling
  loadflow
  merging
  sensitivity
  sld-custom-node
  topology
  security-analysis
  itools-packager
)

run() {
  printf 'Running:'
  printf ' %q' "$@"
  printf '\n'

  "$@"
  local status=$?
  if ((status != 0)); then
    printf 'Failed with exit status %d:' "$status" >&2
    printf ' %q' "$@" >&2
    printf '\n' >&2
    return "$status"
  fi
}

for module in "${TUTORIAL_MODULES[@]}"; do
  run mvn --file "$ROOT_DIR/pom.xml" --projects "$module" compile exec:exec@run || exit "$?"
done

printf 'All tutorials completed successfully.\n'
