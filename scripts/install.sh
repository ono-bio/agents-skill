#!/usr/bin/env bash
# Install the Ono "use-ono" skill into a detected agent's skills directory.
#
# Usage (curl-pipe):
#   curl -fsSL https://raw.githubusercontent.com/ono-bio/agents-skill/main/scripts/install.sh | bash
#
# Or after cloning the repo:
#   ./scripts/install.sh
#
# The script auto-detects Claude Code, Claude Desktop, Cursor, and Codex
# CLI installations on macOS and Linux. If it can't find any, it falls
# back to a manual instructions block.

set -euo pipefail

SOURCE_REPO="https://github.com/ono-bio/agents-skill.git"
SKILL_RELATIVE="plugins/ono/skills/use-ono"
TMP_DIR=""

cleanup() {
    if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
        rm -rf "$TMP_DIR"
    fi
}
trap cleanup EXIT

# ── Resolve the source skill directory ─────────────────────────────────
# If we're running inside a checkout, use it directly. Otherwise clone.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" && pwd 2>/dev/null || echo "")"

if [ -n "$SCRIPT_DIR" ] && [ -d "$SCRIPT_DIR/../$SKILL_RELATIVE" ]; then
    SOURCE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)/$SKILL_RELATIVE"
else
    TMP_DIR="$(mktemp -d)"
    echo "Cloning $SOURCE_REPO …"
    git clone --depth 1 --quiet "$SOURCE_REPO" "$TMP_DIR"
    SOURCE_DIR="$TMP_DIR/$SKILL_RELATIVE"
fi

if [ ! -d "$SOURCE_DIR" ]; then
    echo "ERROR: skill source not found at $SOURCE_DIR" >&2
    exit 1
fi

# ── Detect candidate skills directories ────────────────────────────────
CANDIDATES=()

# Claude Code (`claude` CLI). Standard plugin dir.
if [ -d "$HOME/.claude/plugins" ]; then
    CANDIDATES+=("$HOME/.claude/plugins/ono-skill:Claude Code")
fi

# Claude Desktop (macOS): ~/Library/Application Support/Claude/skills
if [ -d "$HOME/Library/Application Support/Claude" ]; then
    CANDIDATES+=("$HOME/Library/Application Support/Claude/skills/use-ono:Claude Desktop (macOS)")
fi
# Claude Desktop (Linux): ~/.config/Claude/skills
if [ -d "$HOME/.config/Claude" ]; then
    CANDIDATES+=("$HOME/.config/Claude/skills/use-ono:Claude Desktop (Linux)")
fi

# Cursor — usually doesn't have a skills concept yet, but supports MCP.
# We drop the skill into a discoverable docs dir instead.
if [ -d "$HOME/.cursor" ]; then
    CANDIDATES+=("$HOME/.cursor/skills/use-ono:Cursor")
fi

# Codex CLI
if [ -d "$HOME/.codex" ]; then
    CANDIDATES+=("$HOME/.codex/skills/use-ono:Codex CLI")
fi

if [ ${#CANDIDATES[@]} -eq 0 ]; then
    cat <<'EOF' >&2
No supported agent installation detected. Install manually:

  1. Clone: git clone https://github.com/ono-bio/agents-skill.git
  2. Copy:  cp -r agents-skill/plugins/ono/skills/use-ono ~/.<your-agent>/skills/

For the full list of supported agents, see:
  https://ono.bio/agents
EOF
    exit 1
fi

# ── Install into every detected target ─────────────────────────────────
echo
echo "Installing the Ono use-ono skill into:"
for candidate in "${CANDIDATES[@]}"; do
    target="${candidate%%:*}"
    label="${candidate##*:}"
    echo "  · $label  →  $target"
done
echo

for candidate in "${CANDIDATES[@]}"; do
    target="${candidate%%:*}"
    label="${candidate##*:}"

    mkdir -p "$(dirname "$target")"
    rm -rf "$target"
    cp -r "$SOURCE_DIR" "$target"

    echo "✓ $label"
done

cat <<'EOF'

Done.

Next: open your agent and authorize it against the Ono MCP server at
  https://ono.bio/mcp

You can manage scopes and revoke access any time at
  https://ono.bio/settings/agents
EOF
