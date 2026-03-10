#!/bin/bash
# Discord notification for Claude Code
# Sends embed notifications on Stop/Notification events
# Uses per-session color from session registry
set -euo pipefail

WEBHOOK_FILE="$HOME/.claude/.discord-webhook"
SESSIONS_DIR="$HOME/.claude/sessions"
[ -f "$WEBHOOK_FILE" ] || exit 0
DISCORD_WEBHOOK_URL=$(<"$WEBHOOK_FILE")
[ -n "$DISCORD_WEBHOOK_URL" ] || exit 0

INPUT=$(cat)
EVENT=$(echo "$INPUT" | jq -r '.hook_event_name // "unknown"')
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')
SHORT_ID=$(echo "$SESSION_ID" | head -c 8)
CWD=$(echo "$INPUT" | jq -r '.cwd // "unknown"')
PROJECT=$(basename "$CWD")
TIMESTAMP=$(date -u +%Y-%m-%dT%H:%M:%SZ)

MAX_CHUNK=3800
MAX_MESSAGES=5

# Look up session color from registry (fallback: gray)
SESSION_FILE="$SESSIONS_DIR/${SHORT_ID}.json"
if [ -f "$SESSION_FILE" ]; then
  SESSION_COLOR=$(jq -r '.color' "$SESSION_FILE")
else
  SESSION_COLOR=9807270
fi

case "$EVENT" in
  Stop)
    TITLE="⏸️ Waiting for input"
    DESC=$(echo "$INPUT" | jq -r '.last_assistant_message // ""')
    ;;
  Notification)
    NTYPE=$(echo "$INPUT" | jq -r '.notification_type // "unknown"')
    MSG=$(echo "$INPUT" | jq -r '.message // "Notification"')
    case "$NTYPE" in
      permission_prompt)
        TITLE="🔐 Permission required"
        ;;
      idle_prompt)
        # Stop hook already sends full message; skip duplicate
        exit 0
        ;;
      *)
        TITLE="🔔 Notification"
        ;;
    esac
    DESC="$MSG"
    ;;
  *)
    exit 0
    ;;
esac

send_discord() {
  local payload="$1"
  curl -s -X POST "$DISCORD_WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "$payload" >/dev/null 2>&1
}

# Split DESC into chunks for Discord's 4096 char limit
DESC_LEN=${#DESC}
TOTAL_CHUNKS=$(( (DESC_LEN + MAX_CHUNK - 1) / MAX_CHUNK ))
[ "$TOTAL_CHUNKS" -eq 0 ] && TOTAL_CHUNKS=1
[ "$TOTAL_CHUNKS" -gt "$MAX_MESSAGES" ] && TOTAL_CHUNKS=$MAX_MESSAGES

{
  OFFSET=0
  for ((i=1; i<=TOTAL_CHUNKS; i++)); do
    CHUNK="${DESC:$OFFSET:$MAX_CHUNK}"

    if [ "$i" -eq 1 ]; then
      EMBED_TITLE="$TITLE"
      [ "$TOTAL_CHUNKS" -gt 1 ] && EMBED_TITLE="$TITLE (1/$TOTAL_CHUNKS)"

      PAYLOAD=$(jq -n \
        --arg title "$EMBED_TITLE" \
        --arg desc "$CHUNK" \
        --argjson color "$SESSION_COLOR" \
        --arg project "$PROJECT" \
        --arg session "$SHORT_ID" \
        --arg ts "$TIMESTAMP" \
        '{
          embeds: [{
            title: $title,
            description: $desc,
            color: $color,
            fields: [
              { name: "Project", value: $project, inline: true },
              { name: "Session", value: $session, inline: true }
            ],
            footer: { text: "Claude Code" },
            timestamp: $ts
          }]
        }')
    else
      PAYLOAD=$(jq -n \
        --arg title "... ($i/$TOTAL_CHUNKS)" \
        --arg desc "$CHUNK" \
        --argjson color "$SESSION_COLOR" \
        '{
          embeds: [{
            title: $title,
            description: $desc,
            color: $color
          }]
        }')
    fi

    send_discord "$PAYLOAD"

    OFFSET=$((OFFSET + MAX_CHUNK))
    [ "$i" -lt "$TOTAL_CHUNKS" ] && sleep 0.5
  done
} &

exit 0
