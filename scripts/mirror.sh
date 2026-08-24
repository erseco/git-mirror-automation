#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <source-owner/repo> <destination-owner/repo>" >&2
    exit 64
fi

SOURCE_REPOSITORY="$1"
DESTINATION_REPOSITORY="$2"

if [[ -z "${MIRROR_TOKEN:-}" ]]; then
    echo "MIRROR_TOKEN is required." >&2
    exit 78
fi

SOURCE_URL="https://github.com/${SOURCE_REPOSITORY}.git"
DESTINATION_URL="https://x-access-token:${MIRROR_TOKEN}@github.com/${DESTINATION_REPOSITORY}.git"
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

git push \
    --prune \
    destination \
    '+refs/heads/*:refs/heads/*' \
    '+refs/tags/*:refs/tags/*'
