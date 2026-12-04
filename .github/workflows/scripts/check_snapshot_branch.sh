#!/bin/bash
set -euo pipefail

repo=$1
core_version=$2

# Add "-SNAPSHOT" to powsybl-core version if not already there
if [[ "$core_version" == *-SNAPSHOT ]]; then
    core_snapshot_version=$core_version
else
    core_snapshot_version="$core_version-SNAPSHOT"
fi

branch_ref="refs/heads/ci/core-$core_snapshot_version"
if ! BRANCH_REFS=$(git ls-remote --heads "$repo" "$branch_ref"); then
    echo "Failed to query $repo branch" >&2
    exit 1
fi
SNAPSHOT_BRANCH=$(printf '%s\n' "$BRANCH_REFS" | awk -v ref="$branch_ref" '$2 == ref { print $2; exit }')
if [ -z "$SNAPSHOT_BRANCH" ]; then
    SNAPSHOT_BRANCH="main"
fi
SNAPSHOT_BRANCH="${SNAPSHOT_BRANCH#refs/heads/}"

printf 'SNAPSHOT_BRANCH=%s for repo=%s\n' "$SNAPSHOT_BRANCH" "$repo"
printf 'SNAPSHOT_BRANCH=%s\n' "$SNAPSHOT_BRANCH" >> "$GITHUB_ENV"
