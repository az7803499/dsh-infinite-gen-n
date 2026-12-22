#!/usr/bin/env bash
set -euo pipefail

REPO="${HERMES_REPO:-az7803499/dsh-infinite-gen-n}"
REF="${HERMES_REF:-main}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

URL="https://codeload.github.com/$REPO/tar.gz/refs/heads/$REF"
echo "download: $URL"
curl -fsSL "$URL" -o "$TMP/repo.tar.gz"
tar -xzf "$TMP/repo.tar.gz" -C "$TMP"

INSTALL="$(find "$TMP" -path '*/hermes/install.sh' -print -quit)"
if [[ -z "$INSTALL" ]]; then
  echo "hermes/install.sh not found in downloaded archive" >&2
  exit 1
fi

bash "$INSTALL"
