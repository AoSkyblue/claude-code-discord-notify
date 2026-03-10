# Claude Code Discord Notify

Claude Code が「入力待ち」になったとき、**Discord に通知を飛ばすツール**です。

PC から離れていても、スマホの Discord で「あ、Claude が待ってる」とすぐ気づけます。

---

## どんな通知が届く？

| タイミング | 通知内容 |
|-----------|---------|
| **入力待ち** | Claude が作業を終えて、あなたの返答を待っています |
| **権限の承認待ち** | ファイル編集やコマンド実行の許可が必要です |
| **セッション開始** | 新しい Claude Code セッションが始まりました |
| **セッション終了** | セッションが閉じられました |

複数セッションを同時に動かしている場合、セッションごとに色が変わるので見分けやすくなっています。

---

## 必要なもの

- **Claude Code** がインストール済みであること（ターミナルで `claude` と打って動く状態）
- **macOS** または **Linux**（Windows は対象外です）
- **Discord** のアカウントと、通知を受け取りたいサーバーの管理権限

---

## セットアップ手順

### Step 1: ターミナルを開く

まず「ターミナル」を開きます。

- **Mac の場合**: `Command + Space` を押して「ターミナル」と入力 → Enter
- **Linux の場合**: `Ctrl + Alt + T` を押す

黒い（または白い）画面が出てきたら OK です。ここにコマンドを入力していきます。

---

### Step 2: 必要なツールをインストールする

このツールは `jq` と `curl` という2つのコマンドを裏側で使っています。
先にインストールしておく必要があります。

#### Mac の場合

Mac では「Homebrew（ホームブルー）」というツール管理ソフトを使います。

**まず、Homebrew が入っているか確認しましょう。** ターミナルに以下を打って Enter：

```bash
brew --version
```

- **バージョン番号が表示された場合** → Homebrew は入っています。次に進んでください。
- **「command not found」と表示された場合** → Homebrew が入っていません。以下の手順でインストールします。

**Homebrew のインストール方法：**

ターミナルに以下を丸ごとコピー＆ペーストして Enter を押します（1行です）：

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

途中で Mac のパスワードを聞かれることがあります。キーボードで入力して Enter を押してください（入力中は画面に何も表示されませんが、ちゃんと入力されています）。

インストールが終わったら、ターミナルを一度閉じてもう一度開き直してください。

**Homebrew が使える状態になったら、jq と curl をインストールします：**

```bash
brew install jq curl
```

#### Linux（Ubuntu / Debian）の場合

```bash
sudo apt install jq curl
```

パスワードを聞かれたら、PC のログインパスワードを入力して Enter を押してください。

---

### Step 3: Discord の Webhook URL を取得する

「Webhook URL」とは、プログラムから Discord にメッセージを送るための専用の URL（アドレス）です。
これを取得して、このツールに設定します。

1. **Discord アプリ**（PC版 or ブラウザ版）を開く
2. 通知を受け取りたい**サーバー**を開く
3. サーバー名を**右クリック** →「**サーバー設定**」をクリック
4. 左メニューの「**連携サービス**」をクリック
5. 「**ウェブフック**」をクリック
6. 「**新しいウェブフック**」をクリック
7. ウェブフックの名前を「Claude Code」などわかりやすい名前に変更
8. 「チャンネル」で通知を送りたいチャンネルを選ぶ
9. 「**ウェブフック URL をコピー**」をクリック

> コピーした URL は次のステップで使います。
> メモ帳やメモアプリに一度貼り付けて保存しておくと安心です。

---

### Step 4: このツールをインストールする

ターミナルに以下を **1行ずつ** コピー＆ペーストして、それぞれ Enter を押してください。

**1行目：** ツールをダウンロードする

```bash
git clone https://github.com/AoSkyblue/claude-code-discord-notify.git
```

**2行目：** ダウンロードしたフォルダに移動する

```bash
cd claude-code-discord-notify
```

**3行目：** インストールを実行する

```bash
bash install.sh
```

実行すると以下のように聞かれます：

```
Enter your Discord Webhook URL:
```

ここに **Step 3 でコピーした Webhook URL を貼り付けて** Enter を押します。

「Installation complete!」と表示されたら完了です！

---

### Step 5: 動作確認

Claude Code を起動して何か作業させてみてください。
Claude が入力待ちになると、Discord の指定したチャンネルに通知が届きます。

---

## アンインストール（削除したいとき）

ツールを削除したくなったら、ターミナルで以下を実行します：

```bash
cd claude-code-discord-notify
bash uninstall.sh
```

設定ファイルのバックアップを自動で作ってから削除するので、安心して実行できます。

---

## うまくいかないとき（トラブルシューティング）

### 通知が届かない

**1. Webhook URL が正しく設定されているか確認する**

ターミナルで以下を実行してください：

```bash
cat ~/.claude/.discord-webhook
```

`https://discord.com/api/webhooks/...` のような URL が表示されれば OK です。
何も表示されない場合は、もう一度 `bash install.sh` を実行して URL を設定し直してください。

**2. jq と curl が入っているか確認する**

```bash
jq --version
```

```bash
curl --version
```

それぞれバージョン番号が表示されれば OK です。
「command not found」と表示された場合は、Step 2 に戻ってインストールしてください。

**3. Discord 側を確認する**

- Webhook を設定したチャンネルがまだ存在しているか
- Webhook が削除されていないか（サーバー設定 → 連携サービス → ウェブフック で確認）

### 既存の Claude Code の設定が壊れない？

壊れません。

- インストーラーは既存の設定ファイルに**追記**する形で動作します（上書きしません）
- インストール・アンインストール時に自動で**バックアップ**を作成します
- 万が一おかしくなった場合は、`~/.claude/settings.json.backup.xxxxx` というバックアップファイルから復元できます

### 複数の PC で使いたい

各 PC でこのセットアップ手順を繰り返してください。同じ Webhook URL を使えば、同じ Discord チャンネルに通知が届きます。

---

## 仕組み（詳しく知りたい人向け）

Claude Code には「[hooks](https://docs.anthropic.com/en/docs/claude-code/hooks)」という仕組みがあり、特定のタイミングでスクリプトを自動実行できます。

このツールは以下の hooks を登録します：

| hooks イベント | 実行スクリプト | やること |
|---------------|--------------|--------|
| `Stop` | `notify.sh` | Claude が停止して入力待ち → Discord に通知 |
| `Notification` | `notify.sh` | 権限承認が必要 → Discord に通知 |
| `SessionStart` | `session-start.sh` | セッション開始を登録して Discord に通知 |
| `SessionEnd` | `session-end.sh` | セッション終了を登録解除して Discord に通知 |

### インストール後のファイル配置

```
~/.claude/
├── .discord-webhook              ← Webhook URL を保存するファイル
├── sessions/                     ← 動いているセッションの管理フォルダ
│   └── {セッションID}.json
├── hooks/
│   └── discord-notify/
│       ├── notify.sh             ← 通知スクリプト（メイン）
│       ├── session-start.sh      ← セッション開始時のスクリプト
│       └── session-end.sh        ← セッション終了時のスクリプト
└── settings.json                 ← hooks の設定ファイル
```

---

## ライセンス

MIT（誰でも自由に使えます・改変できます・再配布できます）
