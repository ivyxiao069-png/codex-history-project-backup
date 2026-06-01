# 学员安装操作步骤

这份文件只说明怎么启用这个 Skill。真正的备份工作会由 Codex 自动完成，学员不需要理解脚本。

## 第一步：解压文件

把肖沫老师发给你的压缩包解压。

解压后你会看到这个文件夹：

```text
codex-history-project-backup
```

## 第二步：放入 Skills 目录

把 `codex-history-project-backup` 文件夹放进你自己的 Codex Skills 目录。

如果你不知道 Skills 目录在哪里，可以直接问 Codex：

```text
我的 Codex Skills 目录在哪里？请帮我找到，并告诉我这个 Skill 应该放到哪里。
```

## 第三步：让 Codex 启用自动备份

打开 Codex，新建一个对话，输入这句话：

```text
请使用 codex-history-project-backup 这个 Skill，帮我安装 Codex 历史项目自动备份规则。
```

Codex 会自动完成安装。

## 第四步：确认安装结果

安装完成后，你应该看到 Codex 告诉你：

- 备份规则已经写入。
- 每天 00:00 会自动备份。
- 默认备份目录是 `Documents/Codex-Backups`。
- 已经立即执行过一次备份。

## 以后需要做什么

正常情况下，你不需要每天手动备份。

你只需要养成三个习惯：

- 重要项目结束后，把关键结论整理成 Markdown。
- 应用升级、清理缓存、换电脑前，先确认最近有备份。
- 重要项目定期再复制一份到网盘、移动硬盘或系统备份工具。

## 如果不确定是否成功

可以在 Codex 里问：

```text
请检查 codex-history-project-backup 是否已经安装成功，并确认最近一次备份在哪里。
```
