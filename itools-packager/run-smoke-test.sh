#!/usr/bin/env bash
set -uo pipefail

MODULE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$MODULE_DIR/.." && pwd)"
ITOOLS="$MODULE_DIR/target/powsybl/bin/itools"
NETWORK_FILE="$ROOT_DIR/security-analysis/src/main/resources/network.xiidm"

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

run mvn --file "$ROOT_DIR/pom.xml" --projects itools-packager --also-make --activate-profiles smoke-test package || exit "$?"
run "$ITOOLS" plugins-info || exit "$?"
run "$ITOOLS" count-network-lines --case-file "$NETWORK_FILE" || exit "$?"

for script in "$ROOT_DIR"/groovy-modifications/src/main/groovy/com/powsybl/tutorials/groovy_modifications/*.groovy; do
  run "$ITOOLS" run-script --file "$script" || exit "$?"
done
