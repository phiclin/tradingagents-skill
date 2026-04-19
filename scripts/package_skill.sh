#!/usr/bin/env bash
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_NAME="$(basename "$SKILL_DIR")"
PACKAGE_ROOT="${1:-$(dirname "$SKILL_DIR")}"
OUTPUT_ZIP="$PACKAGE_ROOT/${SKILL_NAME}.zip"
TMP_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

mkdir -p "$TMP_DIR/$SKILL_NAME"

rsync -a \
  --exclude '.git' \
  --exclude '__pycache__' \
  --exclude '.pytest_cache' \
  --exclude '.DS_Store' \
  --exclude 'dist' \
  "$SKILL_DIR/" "$TMP_DIR/$SKILL_NAME/"

rm -f "$OUTPUT_ZIP"
(cd "$TMP_DIR" && zip -qr "$OUTPUT_ZIP" "$SKILL_NAME")

printf '%s\n' "$OUTPUT_ZIP"
