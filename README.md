# Claude Code Discord Notify

Get Discord notifications when [Claude Code](https://docs.anthropic.com/en/docs/claude-code) needs your attention.

## What you get

| Event | Notification |
|-------|-------------|
| **Waiting for input** | Claude finished working and needs your response |
| **Permission required** | A tool needs your approval |
| **Session started** | A new Claude Code session began |
| **Session ended** | A session was closed |

Each concurrent session gets a unique embed color, making it easy to tell them apart in Discord.

Long messages are automatically split into multiple embeds (up to 5) to stay within Discord's limits.

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed (`~/.claude/` directory exists)
- `jq` — JSON processor
- `curl` — HTTP client

```bash
# macOS
brew install jq curl

# Ubuntu / Debian
sudo apt install jq curl
```

## Getting a Discord Webhook URL

1. Open your Discord server
2. Go to **Server Settings** → **Integrations** → **Webhooks**
3. Click **New Webhook**
4. Choose the channel for notifications
5. Click **Copy Webhook URL**

## Install

```bash
git clone https://github.com/YOUR_USERNAME/claude-code-discord-notify.git
cd claude-code-discord-notify
bash install.sh
```

The installer will:
1. Ask for your Discord Webhook URL (or keep the existing one)
2. Copy hook scripts to `~/.claude/hooks/discord-notify/`
3. Merge hook entries into `~/.claude/settings.json` (non-destructive, backup created)

## Uninstall

```bash
bash uninstall.sh
```

The uninstaller removes hook scripts and cleans `settings.json` (with backup).

## How it works

This uses Claude Code's [hooks system](https://docs.anthropic.com/en/docs/claude-code/hooks):

- **`Stop` hook** → `notify.sh` — Fires when Claude stops and waits for input
- **`Notification` hook** → `notify.sh` — Fires on permission prompts
- **`SessionStart` hook** → `session-start.sh` — Registers session with a color
- **`SessionEnd` hook** → `session-end.sh` — Cleans up session and notifies

### File layout after install

```
~/.claude/
├── .discord-webhook          # Your webhook URL
├── sessions/                 # Active session tracking
│   └── {session-id}.json
├── hooks/
│   └── discord-notify/
│       ├── notify.sh
│       ├── session-start.sh
│       └── session-end.sh
└── settings.json             # Hooks registered here
```

## License

MIT
