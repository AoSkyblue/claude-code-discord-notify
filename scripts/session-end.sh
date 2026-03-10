#!/bin/bash
# Unregister a Claude Code session and notify Discord
set -euo pipefail

SESSIONS_DIR="$HOME/.claude/sessions"
WEBHOOK_FILE="$HOME/.claude/.discord-webhook"

INPUT=$(cat)
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')
SHORT_ID=$(echo "$SESSION_ID" | head -c 8)
CWD=$(echo "$INPUT" | jq -r '.cwd // "unknown"')
PROJECT=$(basename "$CWD")

SESSION_FILE="$SESSIONS_DIR/${SHORT_ID}.json"

# Read session color before deleting
COLOR=9807270
if [ -f "$SESSION_FILE" ]; then
  COLOR=$(jq -r '.color' "$SESSION_FILE")
  rm -f "$SESSION_FILE"
fi

ACTIVE_COUNT=$(ls "$SESSIONS_DIR"/*.json 2>/dev/null | wc -l | tr -d ' ' || echo "0")

# Notify Discord
if [ -f "$WEBHOOK_FILE" ]; then
  DISCORD_WEBHOOK_URL=$(<"$WEBHOOK_FILE")

  PAYLOAD=$(jq -n \
    --arg project "$PROJECT" \
    --arg session "$SHORT_ID" \
    --argjson color "$COLOR" \
    --arg count "$ACTIVE_COUNT" \
    --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    '{
      embeds: [{
        title: "🔴 Session ended",
        color: $color,
        fields: [
          { name: "Project", value: $project, inline: true },
          { name: "Session", value: $session, inline: true },
          { name: "Remaining", value: $count, inline: true }
        ],
        footer: { text: "Claude Code" },
        timestamp: $ts
      }]
    }')

  curl -s -X POST "$DISCORD_WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD" >/dev/null 2>&1 &
fi

exit 0
