#!/usr/bin/env bash
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_HOME="${TRADINGAGENTS_SKILL_HOME:-$HOME/.cache/tradingagents-skill}"
UPSTREAM_REPO="${TRADINGAGENTS_UPSTREAM_REPO:-https://github.com/TauricResearch/TradingAgents.git}"
UPSTREAM_REF="${TRADINGAGENTS_UPSTREAM_REF:-v0.2.3}"
UPSTREAM_BASE="$SKILL_HOME/upstream"
UPSTREAM_DIR="$UPSTREAM_BASE/TradingAgents"
VENV_DIR="$SKILL_HOME/venv"
INSTALLED_REF_FILE="$SKILL_HOME/.installed-ref"
FORCE_INSTALL=0

if [[ "${1:-}" == "--force" ]]; then
  FORCE_INSTALL=1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "git is required for TradingAgents bootstrap." >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required for TradingAgents bootstrap." >&2
  exit 1
fi

mkdir -p "$UPSTREAM_BASE" "$SKILL_HOME/results" "$SKILL_HOME/cache"

if [[ ! -d "$UPSTREAM_DIR/.git" ]]; then
  git clone "$UPSTREAM_REPO" "$UPSTREAM_DIR"
fi

git -C "$UPSTREAM_DIR" fetch --tags origin
git -C "$UPSTREAM_DIR" checkout --force "$UPSTREAM_REF"

NEED_INSTALL=0
if [[ "$FORCE_INSTALL" -eq 1 ]]; then
  NEED_INSTALL=1
elif [[ ! -x "$VENV_DIR/bin/python" ]]; then
  NEED_INSTALL=1
elif [[ ! -f "$INSTALLED_REF_FILE" ]]; then
  NEED_INSTALL=1
elif [[ "$(cat "$INSTALLED_REF_FILE")" != "$UPSTREAM_REF" ]]; then
  NEED_INSTALL=1
fi

if [[ "$NEED_INSTALL" -eq 1 ]]; then
  python3 -m venv "$VENV_DIR"
  "$VENV_DIR/bin/python" -m pip install --upgrade pip
  "$VENV_DIR/bin/python" -m pip install "$UPSTREAM_DIR"
  printf '%s\n' "$UPSTREAM_REF" > "$INSTALLED_REF_FILE"
fi

cat <<EOF
Skill directory: $SKILL_DIR
Skill home: $SKILL_HOME
Upstream dir: $UPSTREAM_DIR
Virtualenv python: $VENV_DIR/bin/python
Pinned ref: $UPSTREAM_REF
EOF
