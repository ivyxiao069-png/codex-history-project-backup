#!/bin/zsh
set -euo pipefail

CONFIG_FILE="${CONFIG_FILE:-$HOME/.codex-history-backup/config.zsh}"
if [[ -f "$CONFIG_FILE" ]]; then
  source "$CONFIG_FILE"
fi

BACKUP_ROOT="${BACKUP_ROOT:-$HOME/Documents/Codex-Backups}"
STAMP="${STAMP:-$(date '+%Y-%m-%d-%H%M%S')}"
DEST="$BACKUP_ROOT/$STAMP"

PROJECT_ROOTS="${PROJECT_ROOTS:-}"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
OPENCLAW_CODEX_HOME="${OPENCLAW_CODEX_HOME:-$HOME/.openclaw/agents/main/agent/codex-home}"
OPENCLAW_BAK="${OPENCLAW_BAK:-$HOME/.openclaw_bak}"
QCLAW_DATA="${QCLAW_DATA:-$HOME/Library/Application Support/QClaw}"

mkdir -p "$DEST"
MANIFEST="$DEST/backup-manifest.txt"
: > "$MANIFEST"

log() {
  print -r -- "$*" | tee -a "$MANIFEST"
}

safe_name() {
  print -r -- "$1" | sed 's#^/##; s#[ /]#-#g'
}

copy_dir() {
  local src="$1"
  local target="$2"
  if [[ -d "$src" ]]; then
    mkdir -p "$(dirname "$target")"
    rsync -a --delete \
      --exclude '.DS_Store' \
      --exclude 'node_modules' \
      --exclude '.git' \
      --exclude '.next' \
      --exclude '.venv' \
      --exclude '__pycache__' \
      "$src/" "$target/"
    log "OK_DIR $src -> $target"
  else
    log "SKIP_DIR $src"
  fi
}

copy_file() {
  local src="$1"
  local target="$2"
  if [[ -f "$src" ]]; then
    mkdir -p "$(dirname "$target")"
    cp "$src" "$target"
    log "OK_FILE $src -> $target"
  else
    log "SKIP_FILE $src"
  fi
}

log "Codex history backup"
log "timestamp=$STAMP"
log "destination=$DEST"
log ""

if [[ -n "$PROJECT_ROOTS" ]]; then
  IFS=':' read -rA roots <<< "$PROJECT_ROOTS"
  for root in "${roots[@]}"; do
    name="$(safe_name "$root")"
    copy_dir "$root" "$DEST/projects/$name"
  done
else
  log "NO_PROJECT_ROOTS 未识别项目目录，本次仅备份历史、索引与工具数据。"
fi

copy_dir "$CODEX_HOME/sessions" "$DEST/codex/sessions"
copy_file "$CODEX_HOME/state_5.sqlite" "$DEST/codex/state_5.sqlite"
copy_file "$CODEX_HOME/.codex-global-state.json" "$DEST/codex/.codex-global-state.json"
copy_file "$CODEX_HOME/config.toml" "$DEST/codex/config.toml"
copy_file "$CODEX_HOME/logs_2.sqlite" "$DEST/codex/logs_2.sqlite"
copy_file "$CODEX_HOME/goals_1.sqlite" "$DEST/codex/goals_1.sqlite"

copy_dir "$OPENCLAW_CODEX_HOME/sessions" "$DEST/openclaw/current-codex-home/sessions"
copy_file "$OPENCLAW_CODEX_HOME/state_5.sqlite" "$DEST/openclaw/current-codex-home/state_5.sqlite"
copy_file "$OPENCLAW_CODEX_HOME/.codex-global-state.json" "$DEST/openclaw/current-codex-home/.codex-global-state.json"
copy_file "$OPENCLAW_CODEX_HOME/config.toml" "$DEST/openclaw/current-codex-home/config.toml"

copy_dir "$OPENCLAW_BAK" "$DEST/openclaw/openclaw_bak"
copy_dir "$QCLAW_DATA" "$DEST/qclaw"

log ""
log "Backup complete: $DEST"
