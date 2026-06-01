#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
BACKUP_SCRIPT="$SCRIPT_DIR/backup-codex-history.zsh"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.codex-history-backup}"
CONFIG_FILE="$CONFIG_DIR/config.zsh"
RULES_FILE="$CONFIG_DIR/团队备份规则.md"
LOG_DIR="$CONFIG_DIR/logs"
BACKUP_ROOT_DEFAULT="$HOME/Documents/Codex-Backups"

mkdir -p "$CONFIG_DIR" "$LOG_DIR"

detect_project_roots() {
  local -a candidates
  local -a found
  candidates=(
    "$HOME/Documents/Codex"
    "$HOME/Documents/Obsidian"
    "$HOME/Documents/Projects"
    "$HOME/Documents/AI-Projects"
    "$HOME/Documents/ContentOutput"
    "$HOME/Documents/Work"
  )

  for item in "${candidates[@]}"; do
    if [[ -d "$item" ]]; then
      found+=("$item")
    fi
  done

  local joined=""
  for item in "${found[@]}"; do
    if [[ -z "$joined" ]]; then
      joined="$item"
    else
      joined="$joined:$item"
    fi
  done
  print -r -- "$joined"
}

PROJECT_ROOTS_DEFAULT="$(detect_project_roots)"

cat > "$CONFIG_FILE" <<EOF
# Codex 历史项目自动备份配置
# 本文件由 codex-history-project-backup Skill 自动生成。

BACKUP_ROOT="\${BACKUP_ROOT:-$BACKUP_ROOT_DEFAULT}"
PROJECT_ROOTS="\${PROJECT_ROOTS:-$PROJECT_ROOTS_DEFAULT}"
CODEX_HOME="\${CODEX_HOME:-\$HOME/.codex}"
OPENCLAW_CODEX_HOME="\${OPENCLAW_CODEX_HOME:-\$HOME/.openclaw/agents/main/agent/codex-home}"
OPENCLAW_BAK="\${OPENCLAW_BAK:-\$HOME/.openclaw_bak}"
QCLAW_DATA="\${QCLAW_DATA:-\$HOME/Library/Application Support/QClaw}"
EOF

cat > "$RULES_FILE" <<'EOF'
# Codex 历史项目团队备份规则

## 为什么必须备份

AI 协作项目不只包含项目文件，还包含对话上下文、决策过程、版本线索和左侧历史索引。只保存项目文件，可能会导致“文件还在，但历史对话、项目脉络和恢复入口消失”。

## 团队默认规则

- 每天 00:00 自动备份一次 Codex / OpenClaw / QClaw 历史与项目目录。
- 应用升级、清理缓存、迁移电脑、重装系统前，必须先确认最近一次备份存在。
- 重要项目结束后，把关键结论整理成 Markdown，放回项目目录或知识库。
- 不把重要经验只留在聊天窗口里。
- 本地备份之外，定期复制到网盘、外置硬盘或 Time Machine。

## 判断一个项目是否真正安全

- 项目文件还在。
- 对话 JSONL 还在。
- 左侧历史索引还在。
- 关键结论已经沉淀成 Markdown。
- 至少有一份异地备份。
EOF

install_launchd() {
  local plist="$HOME/Library/LaunchAgents/com.codex.history-project-backup.plist"
  mkdir -p "$HOME/Library/LaunchAgents"

  cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.codex.history-project-backup</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>-lc</string>
    <string>set -a; source "$CONFIG_FILE"; set +a; zsh "$BACKUP_SCRIPT"</string>
  </array>
  <key>StartCalendarInterval</key>
  <dict>
    <key>Hour</key>
    <integer>0</integer>
    <key>Minute</key>
    <integer>0</integer>
  </dict>
  <key>StandardOutPath</key>
  <string>$LOG_DIR/nightly-backup.out.log</string>
  <key>StandardErrorPath</key>
  <string>$LOG_DIR/nightly-backup.err.log</string>
  <key>RunAtLoad</key>
  <false/>
</dict>
</plist>
EOF

  launchctl unload "$plist" >/dev/null 2>&1 || true
  launchctl load "$plist"
  print -r -- "OK_LAUNCHD $plist"
}

install_cron_hint() {
  cat > "$CONFIG_DIR/cron.example" <<EOF
0 0 * * * set -a; source "$CONFIG_FILE"; set +a; zsh "$BACKUP_SCRIPT"
EOF
  print -r -- "CRON_EXAMPLE $CONFIG_DIR/cron.example"
}

chmod +x "$BACKUP_SCRIPT"

if [[ "$(uname -s)" == "Darwin" ]]; then
  install_launchd
else
  install_cron_hint
fi

set -a
source "$CONFIG_FILE"
set +a
zsh "$BACKUP_SCRIPT"

print -r -- "规则已写入：$RULES_FILE"
print -r -- "配置已写入：$CONFIG_FILE"
print -r -- "默认备份目录：${BACKUP_ROOT:-$BACKUP_ROOT_DEFAULT}"
print -r -- "自动备份时间：每天 00:00"
