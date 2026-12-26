<#
.SYNOPSIS
    Install or update portmanteau skills for Claude Code or Gemini CLI on Windows.
.DESCRIPTION
    Interactively prompts for target CLI (1 for Claude Code, 2 for Gemini CLI) and copies skills to the respective destination.
#>
param(
    [string]$TargetDir = ""
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$skillsDir = Join-Path $scriptDir "skills"

Write-Host "Select target AI assistant CLI:" -ForegroundColor Cyan
Write-Host "  1) Claude Code (default)"
Write-Host "  2) Gemini CLI"
$choice = Read-Host "Enter choice [1/2] (default 1)"
if ([string]::IsNullOrWhiteSpace($choice)) {
    $choice = "1"
}

if ($TargetDir -eq "") {
    if ($choice -eq "2") {
        $TargetDir = Join-Path $env:USERPROFILE ".gemini\skills"
        $cliName = "Gemini CLI"
    } else {
        $TargetDir = Join-Path $env:USERPROFILE ".claude\skills"
        $cliName = "Claude Code"
    }
} else {
    $cliName = "Custom Path"
}

Write-Host "Installing skills for $cliName to $TargetDir..." -ForegroundColor Cyan

if (-not (Test-Path $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}

$skills = @("invequest", "scenispec", "slicetract", "revjudge", "docdiag", "vericheck", "execbook")

foreach ($name in $skills) {
    $srcPath = Join-Path $skillsDir $name
    $destPath = Join-Path $TargetDir $name
    if (Test-Path $srcPath) {
        if (Test-Path $destPath) {
            Remove-Item -Path $destPath -Recurse -Force
        }
        Copy-Item -Path $srcPath -Destination $destPath -Recurse -Force
        Write-Host "  [installed] $name" -ForegroundColor Green
    }
}

Write-Host "Installation complete!" -ForegroundColor Green
