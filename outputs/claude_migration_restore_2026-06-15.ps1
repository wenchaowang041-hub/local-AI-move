param(
    [string]$BackupRoot = "",
    [switch]$WhatIf
)

$ErrorActionPreference = "Stop"

function Resolve-BackupRoot {
    param([string]$Candidate)
    if ($Candidate) {
        return (Resolve-Path -LiteralPath $Candidate).Path
    }

    $scriptDir = Split-Path -Parent $MyInvocation.ScriptName
    if (Test-Path -LiteralPath (Join-Path $scriptDir ".claude")) {
        return $scriptDir
    }

    throw "BackupRoot was not provided and .claude was not found next to this script."
}

function Backup-ExistingPath {
    param([string]$Path)
    if (Test-Path -LiteralPath $Path) {
        $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
        $backupPath = "$Path.before-claude-migration-$stamp"
        Write-Host "Existing path found; renaming:" -ForegroundColor Yellow
        Write-Host "  $Path"
        Write-Host "  -> $backupPath"
        if (-not $WhatIf) {
            Rename-Item -LiteralPath $Path -NewName (Split-Path -Leaf $backupPath)
        }
    }
}

$root = Resolve-BackupRoot $BackupRoot
$homeDir = [Environment]::GetFolderPath("UserProfile")
$sourceClaude = Join-Path $root ".claude"
$sourceConfig = Join-Path $root ".claude.json"
$targetClaude = Join-Path $homeDir ".claude"
$targetConfig = Join-Path $homeDir ".claude.json"

if (-not (Test-Path -LiteralPath $sourceClaude)) {
    throw "Backup is missing .claude at $sourceClaude"
}

Write-Host "Claude migration restore"
Write-Host "Backup root: $root"
Write-Host "Target home: $homeDir"
Write-Host ""

Backup-ExistingPath $targetClaude
if (Test-Path -LiteralPath $sourceConfig) {
    Backup-ExistingPath $targetConfig
}

Write-Host "Copying .claude..."
if (-not $WhatIf) {
    Copy-Item -LiteralPath $sourceClaude -Destination $targetClaude -Recurse -Force
}

if (Test-Path -LiteralPath $sourceConfig) {
    Write-Host "Copying .claude.json..."
    if (-not $WhatIf) {
        Copy-Item -LiteralPath $sourceConfig -Destination $targetConfig -Force
    }
}

Write-Host ""
Write-Host "Done. Open a new terminal and run: claude --version"
Write-Host "If Claude is not installed on the new computer, install Claude Code first, then run this restore script again."
