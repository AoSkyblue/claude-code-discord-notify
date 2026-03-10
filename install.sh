#!/bin/bash
# Installer for claude-code-discord-notify
# Copies hook scripts and merges settings.json non-destructively
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks/discord-notify"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"
WEBHOOK_FILE="$CLAUDE_DIR/.discord-webhook"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "============================================"
echo "  Claude Code Discord Notify - Installer"
echo "============================================"
echo ""

# Check dependencies
for cmd in jq curl; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "ERROR: '$cmd' is required but not installed."
    echo "  brew install $cmd  (macOS)"
    echo "  apt install $cmd   (Ubuntu/Debian)"
    exit 1
  fi
done

# Check Claude Code directory
if [ ! -d "$CLAUDE_DIR" ]; then
  echo "ERROR: $CLAUDE_DIR not found. Is Claude Code installed?"
  exit 1
fi

# Get Discord Webhook URL
if [ -f "$WEBHOOK_FILE" ]; then
  EXISTING_URL=$(<"$WEBHOOK_FILE")
  echo "Existing webhook URL found: ${EXISTING_URL:0:50}..."
  read -rp "Keep this URL? [Y/n]: " KEEP
  if [[ "$KEEP" =~ ^[Nn] ]]; then
    read -rp "Enter your Discord Webhook URL: " WEBHOOK_URL
    echo "$WEBHOOK_URL" > "$WEBHOOK_FILE"
  fi
else
  echo "To get a Discord Webhook URL:"
  echo "  1. Open Discord > Server Settings > Integrations > Webhooks"
  echo "  2. Click 'New Webhook' and copy the URL"
  echo ""
  read -rp "Enter your Discord Webhook URL: " WEBHOOK_URL
  if [ -z "$WEBHOOK_URL" ]; then
    echo "ERROR: Webhook URL is required."
    exit 1
  fi
  echo "$WEBHOOK_URL" > "$WEBHOOK_FILE"
fi

# Copy hook scripts
echo ""
echo "Installing hook scripts..."
mkdir -p "$HOOKS_DIR"
cp "$SCRIPT_DIR/scripts/notify.sh" "$HOOKS_DIR/"
cp "$SCRIPT_DIR/scripts/session-start.sh" "$HOOKS_DIR/"
cp "$SCRIPT_DIR/scripts/session-end.sh" "$HOOKS_DIR/"
chmod +x "$HOOKS_DIR"/*.sh
echo "  -> $HOOKS_DIR/"

# Create sessions directory
mkdir -p "$CLAUDE_DIR/sessions"

# Merge hooks into settings.json
echo ""
echo "Merging hooks into settings.json..."

# Define the hooks to add
DISCORD_HOOKS=$(cat <<'HOOKJSON'
{
  "Stop": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "~/.claude/hooks/discord-notify/notify.sh",
          "timeout": 5000
        }
      ]
    }
  ],
  "Notification": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "~/.claude/hooks/discord-notify/notify.sh",
          "timeout": 5000
        }
      ]
    }
  ],
  "SessionStart": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "~/.claude/hooks/discord-notify/session-start.sh",
          "timeout": 5000
        }
      ]
    }
  ],
  "SessionEnd": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "~/.claude/hooks/discord-notify/session-end.sh",
          "timeout": 5000
        }
      ]
    }
  ]
}
HOOKJSON
)

if [ ! -f "$SETTINGS_FILE" ]; then
  # No settings.json yet — create one
  echo '{}' | jq --argjson hooks "$DISCORD_HOOKS" '.hooks = $hooks' > "$SETTINGS_FILE"
  echo "  -> Created $SETTINGS_FILE"
else
  # Backup existing settings
  cp "$SETTINGS_FILE" "${SETTINGS_FILE}.backup.$(date +%s)"
  echo "  -> Backup saved"

  # Merge hooks: append discord-notify entries to each event type
  TEMP_FILE=$(mktemp)
  jq --argjson discord "$DISCORD_HOOKS" '
    .hooks //= {} |
    .hooks as $existing |
    reduce ($discord | keys[]) as $event (
      .;
      .hooks[$event] = (($existing[$event] // []) + $discord[$event])
    )
  ' "$SETTINGS_FILE" > "$TEMP_FILE"
  mv "$TEMP_FILE" "$SETTINGS_FILE"
  echo "  -> Merged into $SETTINGS_FILE"
fi

echo ""
echo "============================================"
echo "  Installation complete!"
echo "============================================"
echo ""
echo "You will now receive Discord notifications when:"
echo "  - Claude Code is waiting for your input"
echo "  - Claude Code needs permission approval"
echo "  - A session starts or ends"
echo ""
echo "To uninstall: bash $(dirname "$0")/uninstall.sh"
