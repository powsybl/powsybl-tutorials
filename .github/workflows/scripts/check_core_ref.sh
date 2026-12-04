#!/bin/bash
set -euo pipefail

# Find if a "ci_ref" tag exists. Query only the tag namespace; a same-named branch is deliberately ignored.
if ! TAG_REFS=$(git ls-remote --tags "https://github.com/powsybl/powsybl-core.git" 'refs/tags/ci_ref'); then
    echo "Failed to query powsybl-core tags" >&2
    exit 1
fi

CORE_REF=$(printf '%s\n' "$TAG_REFS" | awk '$2 == "refs/tags/ci_ref" { print $2; exit }')
if [ -z "$CORE_REF" ]; then
    CORE_REF="refs/heads/main"
fi
printf 'CORE_REF=%s\n' "$CORE_REF"
printf 'CORE_REF=%s\n' "$CORE_REF" >> "$GITHUB_ENV"
