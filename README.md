# Claude Code Discord Notify

Claude Code が「入力待ち」になったとき、Discord に通知を飛ばすツールです。

PC から離れていても、スマホの Discord で「あ、Claude が待ってる」とすぐ気づけます。

## どんな通知が届く？

| タイミング | 通知内容 |
|-----------|---------|
| **入力待ち** | Claude が作業を終えて、あなたの返答を待っています |
| **権限の承認待ち** | ファイル編集やコマンド実行の許可が必要です |
| **セッション開始** | 新しい Claude Code セッションが始まりました |
| **セッション終了** | セッションが閉じられました |

複数セッションを同時に動かしている場合、セッションごとに色が変わるので見分けやすくなっています。

## 必要なもの

- **Claude Code** がインストール済みであること（ターミナルで `claude` コマンドが使える状態）
- **macOS** または **Linux**
- **Discord** のアカウントと、通知を受け取りたいサーバーの管理権限

## セットアップ手順

### Step 1: 事前準備（ツールのインストール）

このツールは `jq` と `curl` という2つのコマンドを使います。
ターミナルを開いて、以下を実行してください。

**macOS の場合：**

```bash
brew install jq curl
```

> `brew` が使えない場合は、先に [Homebrew](https://brew.sh/ja/) をインストールしてください。

**Ubuntu / Debian の場合：**

```bash
sudo apt install jq curl
```

### Step 2: Discord の Webhook URL を取得する

Webhook URL とは、Discord にメッセージを送るための専用 URL です。
以下の手順で取得します。

1. Discord アプリを開く
2. 通知を受け取りたいサーバーの **サーバー設定** を開く（サーバー名を右クリック → 「サーバー設定」）
3. 左メニューから **連携サービス** をクリック
4. **ウェブフック** をクリック
5. **新しいウェブフック** をクリック
6. 名前を「Claude Code」などに変更し、通知を送りたいチャンネルを選ぶ
7. **ウェブフック URL をコピー** をクリック

> コピーした URL は次のステップで使います。メモ帳などに貼り付けておいてください。

### Step 3: インストール

ターミナルを開いて、以下の3行を順番に実行します。

```bash
git clone https://github.com/AoSkyblue/claude-code-discord-notify.git
cd claude-code-discord-notify
bash install.sh
```

実行すると「Webhook URL を入力してください」と聞かれるので、Step 2 でコピーした URL を貼り付けて Enter を押します。

これだけで完了です！

### 動作確認

Claude Code を起動して何か作業させてみてください。Claude が入力待ちになると、Discord に通知が届きます。

## アンインストール（削除したいとき）

```bash
cd claude-code-discord-notify
bash uninstall.sh
```

設定ファイルのバックアップを自動で作成してから削除するので、安心して実行できます。

## 仕組み（詳しく知りたい人向け）

Claude Code には「[hooks](https://docs.anthropic.com/en/docs/claude-code/hooks)」という仕組みがあり、特定のイベントが起きたときにスクリプトを自動実行できます。

このツールは以下の hooks を登録します：

| hooks イベント | 実行されるスクリプト | やること |
|---------------|-------------------|--------|
| `Stop` | `notify.sh` | Claude が停止 → Discord に通知 |
| `Notification` | `notify.sh` | 権限承認が必要 → Discord に通知 |
| `SessionStart` | `session-start.sh` | セッション登録 + 開始通知 |
| `SessionEnd` | `session-end.sh` | セッション解除 + 終了通知 |

### インストール後のファイル配置

```
~/.claude/
├── .discord-webhook              ← Webhook URL を保存
├── sessions/                     ← アクティブなセッションの管理
│   └── {セッションID}.json
├── hooks/
│   └── discord-notify/
│       ├── notify.sh             ← 通知スクリプト（メイン）
│       ├── session-start.sh      ← セッション開始時
│       └── session-end.sh        ← セッション終了時
└── settings.json                 ← hooks の登録先
```

## よくある質問

**Q: 通知が届かない**
- Webhook URL が正しいか確認してください（`cat ~/.claude/.discord-webhook` で表示できます）
- `jq` と `curl` がインストールされているか確認してください（`jq --version` と `curl --version` で確認）

**Q: 既存の Claude Code の設定が壊れない？**
- インストーラーは既存の `settings.json` に追記する形で動作します。上書きはしません
- インストール・アンインストール時に自動でバックアップを作成します

**Q: 複数の PC で使いたい**
- 各 PC でインストール手順を繰り返してください。同じ Webhook URL を使えます

## ライセンス

MIT（自由に使えます）
