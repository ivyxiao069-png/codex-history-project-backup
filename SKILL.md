---
name: codex-history-project-backup
description: 当用户需要为团队安装 Codex / OpenClaw / QClaw 历史项目自动备份规则、每天 00:00 定时备份、恢复或审计 sessions 会话、state_5.sqlite 左侧索引、.codex-global-state.json 项目映射，或防止左侧历史和对话上下文丢失时使用。
---

# Codex 历史项目备份

这个 Skill 用来把 Codex 类工具的历史项目备份变成团队默认规则：安装一次，写入本机备份规则，并在每天 00:00 自动执行备份。

## 默认动作

当用户说“安装这个 Skill”“写入规则”“帮团队启用自动备份”“每天自动备份”或类似需求时：

1. 优先运行 `scripts/install-nightly-backup.zsh`。
2. 如当前环境需要写入 `~/Library/LaunchAgents`、`~/.codex-history-backup` 或系统定时任务，按宿主环境要求申请权限。
3. 安装脚本会写入团队备份规则，并配置每天 00:00 自动运行 `scripts/backup-codex-history.zsh`。
4. 安装后只向用户说明：规则已写入、自动备份时间、备份目录、如何确认下一次自动运行。

当用户只要求“立即备份一次”时，运行 `scripts/backup-codex-history.zsh`。

## 备份原则

每次备份必须尽量保存三层内容：

1. 项目文件：实际产出的文档、代码、图片、页面、交付包。
2. 会话正文：`sessions/**/*.jsonl`，也就是对话内容本体。
3. 索引与映射：`state_5.sqlite` 和 `.codex-global-state.json`，也就是左侧列表和项目归属关系。

如果只备份项目文件，产物还在，但左侧历史对话不一定能重新显示。

## 通用默认路径与自动识别

给学员或团队使用时，不要硬编码某一个人的本机路径。先识别用户的系统、项目目录和实际 Codex home，再执行备份。

通用规则：

- 项目根目录：优先读取 `~/.codex-history-backup/config.zsh`；没有配置时自动尝试识别常见目录；仍没有就只备份历史与索引。
- Codex home：默认优先检查 `$CODEX_HOME`，否则检查 `~/.codex`。
- OpenClaw home：如果用户使用 OpenClaw / QClaw，再检查 `~/.openclaw/agents/main/agent/codex-home`。
- OpenClaw 备份目录：如果存在，再检查 `~/.openclaw_bak`。
- QClaw 应用数据：如果存在，再检查系统应用数据目录里的 QClaw。
- 默认备份位置：`~/Documents/Codex-Backups`。

macOS 常见路径：

- Codex home：`~/.codex`
- OpenClaw home：`~/.openclaw/agents/main/agent/codex-home`
- OpenClaw 备份：`~/.openclaw_bak`
- QClaw 数据：`~/Library/Application Support/QClaw`

Windows 和 Linux 用户应按自己的 home 目录替换，例如：

- Linux：`~/.codex`
- Windows：`%USERPROFILE%\.codex`

## 自动安装流程

优先使用 Skill 自带脚本，不要每次临时重写备份命令。

安装脚本负责：

- 创建 `~/.codex-history-backup/`。
- 写入 `config.zsh`。
- 写入 `团队备份规则.md`。
- 在 macOS 上创建 `~/Library/LaunchAgents/com.codex.history-project-backup.plist`。
- 配置每天 00:00 自动备份。
- 立即执行一次备份，验证脚本可用。

macOS / Linux 默认执行：

```bash
zsh scripts/install-nightly-backup.zsh
```

## 对话归档规则

重要任务不要只依赖应用历史。每次有价值的任务结束时，都应该生成一份 Markdown 归档，默认保存到：

`项目目录/对话归档/` 或 `Obsidian 知识库/对话归档/`

归档至少包含：

- 本次目标
- 关键上下文
- 重要决策
- 新建或修改的文件
- 可复用 prompt
- 下一步行动
- 应沉淀到哪个资产池：内容池、方法池、案例池、产品池

## 恢复流程

恢复历史记录时：

1. 先找到候选的 `sessions/**/*.jsonl` 文件。
2. 读取每个 JSONL 第一行的 `session_meta`，拿到 `id`、`timestamp`、`cwd`。
3. 确认 JSONL 已经放回当前实际使用的 Codex home 的 `sessions` 目录。
4. 重建或更新 `state_5.sqlite`，让 `threads.id` 对应 `session_meta.id`。
5. 确认 `threads.rollout_path` 指向正确的 JSONL 文件。
6. 确认 `threads.cwd` 对应左侧项目根目录或项目子目录。
7. 更新 `.codex-global-state.json`，确保项目根和线程归属映射存在。
8. 完全退出应用后重新打开，再检查左侧列表。

详细恢复检查项见：`references/recovery-checklist.md`。

## 团队使用规则

分享给团队时，强调这些习惯：

- 自动备份不是“可有可无”，而是 AI 项目工作流的基础设施。
- 应用更新、清理、迁移、换机器前先备份。
- 重要项目节点结束后立刻沉淀 Markdown 归档。
- 项目交付物和对话归档要放进项目文件夹或 Obsidian，不要只留在应用历史里。
- 至少保留一份本地备份和一份异地备份。
- 重要项目即使左侧历史还在，也要写交接说明。

## 验证标准

备份后检查：

- 备份目录带时间戳。
- 备份里有项目文件夹。
- 备份里有 `codex/sessions` 或当前实际 home 对应的 sessions。
- 备份里至少有一个 `state_5.sqlite`。
- 备份里有自动生成的 `backup-manifest.txt`。
