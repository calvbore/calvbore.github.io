#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

CONFIG="vault.local"
if [ ! -f "$CONFIG" ]; then
    echo "error: $CONFIG not found." >&2
    echo "Copy vault.local.example to vault.local and set VAULT_SOURCE to this machine's blog folder." >&2
    exit 1
fi

# shellcheck disable=SC1090
source "./$CONFIG"

if [ -z "${VAULT_SOURCE:-}" ]; then
    echo "error: VAULT_SOURCE is not set in $CONFIG." >&2
    exit 1
fi
if [ ! -d "$VAULT_SOURCE" ]; then
    echo "error: VAULT_SOURCE is not a directory: $VAULT_SOURCE" >&2
    exit 1
fi

mkdir -p posts

count=0
shopt -s nullglob
for f in "$VAULT_SOURCE"/*.md; do
    cp -v -- "$f" posts/
    count=$((count + 1))
done
shopt -u nullglob

if [ "$count" -eq 0 ]; then
    echo "No .md files found in $VAULT_SOURCE."
else
    echo "$count .md file(s) synced to posts/."
fi
echo "Review the posts, then run ./publish-from-vault.sh or python3 publish.py."