# 恢复检查清单

当需要恢复丢失的 Codex / OpenClaw / QClaw 左侧历史记录时，使用这份清单。

## 1. 确认当前实际使用的 Home

先检查可能的 home 目录：

- `~/.codex`
- `~/.openclaw/agents/main/agent/codex-home`
- `~/.openclaw_bak/**/codex-home`
- `~/Documents/Codex-Backups/**`

当前应用正在写入新会话的那个 home，才是真正应该恢复的目标目录。

如果用户设置了 `$CODEX_HOME`，优先检查 `$CODEX_HOME`。

Windows 用户把 `~` 替换为自己的用户目录，例如 `%USERPROFILE%`。

## 2. 检查会话文件

查找会话文件：

```bash
find "$HOME/.codex" "$HOME/.openclaw" "$HOME/.openclaw_bak" -type f -name 'rollout-*.jsonl' -print
```

如果用户有自定义备份目录，也要把该目录加入搜索范围。

检查每个 JSONL 第一行：

```bash
head -1 path/to/rollout.jsonl
```

重点字段：

- `payload.id`
- `payload.timestamp`
- `payload.cwd`
- `payload.source`
- `payload.model_provider`

## 3. 恢复左侧列表索引

在目标 active home 中：

- 把 JSONL 文件复制到 `sessions/YYYY/MM/DD/`。
- 打开 `state_5.sqlite`。
- 确认 `threads` 表中每个会话都有一条记录。
- 让 `threads.id` 对应 `session_meta.id`。
- 让 `threads.rollout_path` 指向复制后的 JSONL 文件。
- 让 `threads.cwd` 指向应该出现在左侧列表里的项目目录。
- 设置 `archived = 0`。
- 如果界面隐藏空会话或系统会话，设置 `has_user_event = 1`。

## 4. 恢复项目映射

如果存在 `.codex-global-state.json`，需要更新：

- 把项目根目录加入 `project-order`。
- 把项目根目录加入 `active-workspace-roots`。
- 把项目根目录加入 `electron-saved-workspace-roots`。
- 确认 `thread-workspace-root-hints[thread_id]` 指向项目根目录。
- 从 `projectless-thread-ids` 里移除该会话 ID。

## 5. 验证

修改完成后：

1. 完全退出应用，不只是关闭窗口。
2. 重新打开应用。
3. 检查项目根目录是否出现。
4. 检查预期的会话标题是否出现。
5. 如果没有出现，确认当前应用是否真的在读取你恢复的 home。

## 常见失败原因

- 恢复了 `~/.codex`，但应用实际使用的是 `~/.openclaw/agents/main/agent/codex-home`。
- 只复制了项目文件，没有恢复 `sessions/**/*.jsonl`。
- 恢复了 JSONL 文件，但没有恢复或重建 `state_5.sqlite`。
- `threads.cwd` 指向临时目录或旧项目根目录。
- 应用没有完全退出，缓存没有重新加载。
