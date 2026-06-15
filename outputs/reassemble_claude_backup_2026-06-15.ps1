$ErrorActionPreference = "Stop"

$scriptPath = if ($PSCommandPath) { $PSCommandPath } else { $MyInvocation.MyCommand.Path }
$scriptDir = Split-Path -Parent $scriptPath
$partsDir = Join-Path $scriptDir "backup-parts"
$outputZip = Join-Path $scriptDir "claude_migration_full_2026-06-15.zip"
$hashFile = Join-Path $scriptDir "claude_migration_full_2026-06-15.zip.sha256"

if (-not (Test-Path -LiteralPath $partsDir)) {
    throw "Missing backup parts directory: $partsDir"
}

$parts = Get-ChildItem -LiteralPath $partsDir -Filter "*.part*" | Sort-Object Name
if ($parts.Count -eq 0) {
    throw "No .part* files found in $partsDir"
}

Write-Host "Reassembling Claude backup zip from $($parts.Count) parts..."

if (Test-Path -LiteralPath $outputZip) {
    Remove-Item -LiteralPath $outputZip -Force
}

$outStream = [System.IO.File]::Open($outputZip, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write)
try {
    foreach ($part in $parts) {
        Write-Host "Adding $($part.Name)"
        $inStream = [System.IO.File]::OpenRead($part.FullName)
        try {
            $inStream.CopyTo($outStream)
        }
        finally {
            $inStream.Dispose()
        }
    }
}
finally {
    $outStream.Dispose()
}

if (Test-Path -LiteralPath $hashFile) {
    $expected = ((Get-Content -LiteralPath $hashFile -Raw).Trim() -split "\s+")[0].ToUpperInvariant()
    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $outputZip).Hash.ToUpperInvariant()
    if ($expected -ne $actual) {
        throw "SHA256 mismatch. Expected $expected but got $actual"
    }
    Write-Host "SHA256 verified: $actual"
}

Write-Host "Done: $outputZip"
Write-Host "Next: run .\claude_migration_restore_2026-06-15.ps1 after extracting the zip, or copy the zip to your migration location."
