# local-AI-move

本仓库用于记录本地 AI 工具迁移资料。

当前已整理 Claude 本地迁移说明、恢复脚本、备份清单、SHA256 校验文件和完整备份包分片。

注意：完整 Claude 备份包可能包含登录状态、会话历史、粘贴缓存、本地项目路径和环境信息。请保持仓库为 private，不要公开分享。

## 新电脑恢复流程

```powershell
git clone https://github.com/wenchaowang041-hub/local-AI-move.git
cd local-AI-move\outputs
Set-ExecutionPolicy -Scope Process Bypass
.\reassemble_claude_backup_2026-06-15.ps1
Expand-Archive .\claude_migration_full_2026-06-15.zip -DestinationPath .\claude_migration_full_2026-06-15
cd .\claude_migration_full_2026-06-15
.\claude_migration_restore_2026-06-15.ps1
```

GitHub 普通 git 单文件限制约 100 MB，所以完整 zip 被拆成 `outputs/backup-parts/*.part` 提交。合并脚本会自动校验 SHA256。
