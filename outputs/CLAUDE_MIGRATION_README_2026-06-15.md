# Claude 本地迁移备份

生成日期：2026-06-15

这个迁移包用于把当前电脑的 Claude 本地状态迁移到新电脑。备份范围包括：

- `C:\Users\王文超\.claude`
- `C:\Users\王文超\.claude.json`

## 在新电脑恢复

1. 先安装 Claude / Claude Code。
2. 解压 `claude_migration_full_2026-06-15.zip`。
3. 以 PowerShell 运行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\claude_migration_restore_2026-06-15.ps1
```

如果恢复脚本不在解压目录内，可以显式指定备份目录：

```powershell
.\claude_migration_restore_2026-06-15.ps1 -BackupRoot "D:\path\to\unzipped\claude_migration_full_2026-06-15"
```

脚本会在复制前把新电脑已有的 `%USERPROFILE%\.claude` 和 `%USERPROFILE%\.claude.json` 改名为 `*.before-claude-migration-时间戳`，不会直接删除。

## 迁移后检查

```powershell
claude --version
claude
```

如果登录状态没有迁移成功，重新登录即可；本地会话、项目历史、插件和设置仍在备份里。

## 注意

这个备份可能包含会话历史、粘贴缓存、项目路径、环境信息或登录相关配置。建议只通过可信移动硬盘、加密网盘或局域网传输，不要公开分享。
