#!/usr/bin/env bash

set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
    echo "Usage: $0 <source-owner/repo> <destination-owner/repo> [prune]" >&2
    exit 64
fi

SOURCE_REPOSITORY="$1"
DESTINATION_REPOSITORY="$2"
PRUNE="${3:-true}"

if [[ "${PRUNE}" != "true" && "${PRUNE}" != "false" ]]; then
    echo "prune must be true or false." >&2
    exit 64
fi

if [[ -z "${MIRROR_TOKEN:-}" ]]; then
    echo "MIRROR_TOKEN is required." >&2
    exit 78
fi

SOURCE_URL="https://github.com/${SOURCE_REPOSITORY}.git"
DESTINATION_URL="https://github.com/${DESTINATION_REPOSITORY}.git"
AUTH_HEADER="Authorization: Basic $(printf 'x-access-token:%s' "${MIRROR_TOKEN}" | base64 | tr -d '\n')"
WORKDIR="$(mktemp -d)"

cleanup() {
    rm -rf "${WORKDIR}"
}
trap cleanup EXIT

cd "${WORKDIR}"
git init --bare mirror.git >/dev/null
cd mirror.git

git remote add source "${SOURCE_URL}"
git remote add destination "${DESTINATION_URL}"

git fetch \
    --prune \
    --prune-tags \
    source \
    '+refs/heads/*:refs/heads/*' \
    '+refs/tags/*:refs/tags/*'

PRUNE_ARGS=()
if [[ "${PRUNE}" == "true" ]]; then
    PRUNE_ARGS+=(--prune)
fi

git \
    -c http.extraHeader="${AUTH_HEADER}" \
    push \
    "${PRUNE_ARGS[@]}" \
    destination \
    '+refs/heads/*:refs/heads/*' \
    '+refs/tags/*:refs/tags/*'
