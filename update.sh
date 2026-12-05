#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if ! command -v nix >/dev/null 2>&1; then
  echo "error: nix is required" >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1 || ! command -v dpkg-deb >/dev/null 2>&1; then
  if [ -z "${VIMEWORLD_UPDATE_IN_NIX:-}" ]; then
    export VIMEWORLD_UPDATE_IN_NIX=1
    exec nix shell nixpkgs#jq nixpkgs#dpkg nixpkgs#curl -c bash "$SCRIPT_DIR/update.sh" "$@"
  fi
  echo "error: jq/dpkg-deb are still missing inside the Nix shell" >&2
  exit 1
fi

URL="https://launcher.vimeworld.com/VimeWorld.deb"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> Downloading $URL"
curl -fsSL "$URL" -o "$TMP/VimeWorld.deb"

echo "==> Reading version"
dpkg-deb -x "$TMP/VimeWorld.deb" "$TMP/root"
VERSION="$(cat "$TMP/root/usr/lib/vimeworld/version")"

echo "==> Hashing"
HASH="$(nix hash file --type sha256 --sri "$TMP/VimeWorld.deb")"

OLD_VERSION="$(jq -r .version sources.json 2>/dev/null || echo '')"
OLD_HASH="$(jq -r .hash sources.json 2>/dev/null || echo '')"

if [ "$VERSION" = "$OLD_VERSION" ] && [ "$HASH" = "$OLD_HASH" ]; then
  echo "==> Up to date ($VERSION)"
  exit 0
fi

echo "==> $OLD_VERSION -> $VERSION"
jq -n \
  --arg version "$VERSION" \
  --arg url "$URL" \
  --arg hash "$HASH" \
  '{ version: $version, url: $url, hash: $hash }' > sources.json

if [ "${SKIP_BUILD:-0}" != "1" ]; then
  nix build .# --no-link -L
fi
