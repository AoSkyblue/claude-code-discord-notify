#!/bin/bash
# Register a new Claude Code session with an assigned embed color
# and notify Discord about session start
set -euo pipefail

SESSIONS_DIR="$HOME/.claude/sessions"
WEBHOOK_FILE="$HOME/.claude/.discord-webhook"
mkdir -p "$SESSIONS_DIR"

INPUT=$(cat)
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')
CWD=$(echo "$INPUT" | jq -r '.cwd // "unknown"')
PROJECT=$(basename "$CWD")

# Color palette (8 distinct embed colors)
COLORS=(3447003 3066993 10181046 15105570 15158332 1752220 15844367 15277667)
#       Blue    Green   Purple   Orange   Red      Teal    Gold     Pink

# Find first unused color
USED=$(cat "$SESSIONS_DIR"/*.json 2>/dev/null | jq -r '.color' | sort -u || true)
ASSIGNED=""
for C in "${COLORS[@]}"; do
  if ! echo "$USED" | grep -q "^${C}$"; then
    ASSIGNED="$C"
    break
  fi
done
# Fallback: if all colors used, pick by session count
[ -z "$ASSIGNED" ] && ASSIGNED="${COLORS[$(ls "$SESSIONS_DIR"/*.json 2>/dev/null | wc -l | tr -d ' ') % ${#COLORS[@]}]}"

SHORT_ID=$(echo "$SESSION_ID" | head -c 8)

# Save session file
jq -n \
  --arg sid "$SESSION_ID" \
  --arg short "$SHORT_ID" \
  --arg project "$PROJECT" \
  --arg cwd "$CWD" \
  --argjson color "$ASSIGNED" \
  --arg started "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  '{
    session_id: $sid,
    short_id: $short,
    project: $project,
    cwd: $cwd,
    color: $color,
    started_at: $started
  }' > "$SESSIONS_DIR/${SHORT_ID}.json"

# Notify Discord about new session
if [ -f "$WEBHOOK_FILE" ]; then
  DISCORD_WEBHOOK_URL=$(<"$WEBHOOK_FILE")
  ACTIVE_COUNT=$(ls "$SESSIONS_DIR"/*.json 2>/dev/null | wc -l | tr -d ' ')

  PAYLOAD=$(jq -n \
    --arg project "$PROJECT" \
    --arg session "$SHORT_ID" \
    --argjson color "$ASSIGNED" \
    --arg cwd "$CWD" \
    --arg count "$ACTIVE_COUNT" \
    --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    '{
      embeds: [{
        title: "🟢 Session started",
        color: $color,
        fields: [
          { name: "Project", value: $project, inline: true },
          { name: "Session", value: $session, inline: true },
          { name: "Active Sessions", value: $count, inline: true },
          { name: "Directory", value: $cwd, inline: false }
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
