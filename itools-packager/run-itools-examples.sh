#!/usr/bin/env bash
set -uo pipefail

MODULE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$MODULE_DIR/.." && pwd)"
ITOOLS="$MODULE_DIR/target/powsybl/bin/itools"
NETWORK_FILE="$ROOT_DIR/security-analysis/src/main/resources/network.xiidm"

if [[ ! -f "$ITOOLS" || ! -x "$ITOOLS" ]] \
  || ! count_jar=$(find "$MODULE_DIR/target/powsybl/share/java" -type f -name 'powsybl-count-network-lines-*.jar' -print -quit) \
  || [[ -z "$count_jar" ]]; then
  printf 'ERROR: iTools must be packaged first, with profile "extra-packages" enabled. Execute command: \nmvn clean package --file %q --projects %q --also-make --activate-profiles extra-packages\n' "$ROOT_DIR/pom.xml" "$(basename "$MODULE_DIR")" >&2
  exit 1
fi

printf "### iTools plugins-info ###\n"
"$ITOOLS" plugins-info || exit "$?"

printf "\n### iTools custom command (count-network-lines) ###\n"
"$ITOOLS" count-network-lines --case-file "$NETWORK_FILE" || exit "$?"

printf "\n### iTools run-script ###\n"
for script in "$ROOT_DIR"/groovy-modifications/src/main/groovy/com/powsybl/tutorials/groovy_modifications/*.groovy; do
  printf "# script :%q\n" "$script"
  "$ITOOLS" run-script --file "$script" || exit "$?"
done
