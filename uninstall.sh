#!/bin/bash
# Uninstaller for claude-code-discord-notify
# Removes hook scripts and cleans up settings.json
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks/discord-notify"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"
WEBHOOK_FILE="$CLAUDE_DIR/.discord-webhook"

echo "============================================"
echo "  Claude Code Discord Notify - Uninstaller"
echo "============================================"
echo ""

# Remove hook scripts
if [ -d "$HOOKS_DIR" ]; then
  rm -rf "$HOOKS_DIR"
  echo "Removed $HOOKS_DIR"
else
  echo "Hook scripts not found (already removed?)"
fi

# Remove webhook URL file
read -rp "Remove Discord Webhook URL file? [y/N]: " REMOVE_WEBHOOK
if [[ "$REMOVE_WEBHOOK" =~ ^[Yy] ]]; then
  rm -f "$WEBHOOK_FILE"
  echo "Removed $WEBHOOK_FILE"
fi

# Clean up sessions directory
read -rp "Remove session tracking files? [y/N]: " REMOVE_SESSIONS
if [[ "$REMOVE_SESSIONS" =~ ^[Yy] ]]; then
  rm -rf "$CLAUDE_DIR/sessions"
  echo "Removed $CLAUDE_DIR/sessions/"
fi

# Remove discord-notify hooks from settings.json
if [ -f "$SETTINGS_FILE" ]; then
  echo ""
  echo "Cleaning up settings.json..."

  cp "$SETTINGS_FILE" "${SETTINGS_FILE}.backup.$(date +%s)"

  TEMP_FILE=$(mktemp)
  jq '
    if .hooks then
      .hooks |= with_entries(
        .value |= map(
          .hooks |= map(
            select(.command | test("discord-notify") | not)
          ) |
          select(.hooks | length > 0)
        ) |
        select(length > 0)
      )
    else . end
  ' "$SETTINGS_FILE" > "$TEMP_FILE"
  mv "$TEMP_FILE" "$SETTINGS_FILE"
  echo "  -> Cleaned settings.json (backup saved)"
fi

echo ""
echo "============================================"
echo "  Uninstallation complete!"
echo "============================================"
