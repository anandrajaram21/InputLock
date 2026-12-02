#!/usr/bin/env bash
# InputLock installer:
#   curl -fsSL https://raw.githubusercontent.com/anandrajaram21/InputLock/main/install.sh | bash
set -euo pipefail

REPO="anandrajaram21/InputLock"
URL="https://github.com/$REPO/releases/latest/download/InputLock.zip"

DEST="/Applications"
[[ -w "$DEST" ]] || DEST="$HOME/Applications"
mkdir -p "$DEST"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "→ Downloading InputLock…"
curl -fsSL "$URL" -o "$TMP/InputLock.zip"

echo "→ Installing to $DEST…"
pkill -x InputLock 2>/dev/null || true
rm -rf "$DEST/InputLock.app"
ditto -x -k "$TMP/InputLock.zip" "$DEST"
xattr -dr com.apple.quarantine "$DEST/InputLock.app" 2>/dev/null || true

open "$DEST/InputLock.app"
echo "✓ InputLock is running. Look for the mic icon in your menu bar."
