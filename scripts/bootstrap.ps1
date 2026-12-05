#requires -Version 5.1
<#
.SYNOPSIS
    Clone the upstream reference projects into third_party/ (optional).
.DESCRIPTION
    TideCall does not vendor upstream code. This script only fetches local
    copies so you can read or run them side by side. Clones are gitignored.
.PARAMETER OpenLLMVtuber
    Git URL to use. Point this at your own fork if you need to patch it.
.EXAMPLE
    ./scripts/bootstrap.ps1
.EXAMPLE
    ./scripts/bootstrap.ps1 -OpenLLMVtuber https://github.com/me/Open-LLM-VTuber.git
#>
[CmdletBinding()]
param(
    [string]$Root = (Join-Path $PSScriptRoot '..\third_party'),
    [string]$OpenLLMVtuber = 'https://github.com/Open-LLM-VTuber/Open-LLM-VTuber.git',
    [string]$AITuberKit = 'https://github.com/tegnike/aituber-kit.git'
)

$ErrorActionPreference = 'Stop'
$Root = [IO.Path]::GetFullPath($Root)
New-Item -ItemType Directory -Force -Path $Root | Out-Null

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'Git is required. Install it from https://git-scm.com/download/win and reopen the terminal.'
}

function Copy-Upstream {
    param([string]$Url, [string]$Name)

    $destination = Join-Path $Root $Name
    if (Test-Path $destination) {
        Write-Host "skip   $Name (already present)"
        return
    }

    Write-Host "clone  $Name"
    & git clone --depth 1 $Url $destination
    if ($LASTEXITCODE -ne 0) {
        throw "git clone failed for $Name ($Url)"
    }
}

Copy-Upstream -Url $OpenLLMVtuber -Name 'Open-LLM-VTuber'
Copy-Upstream -Url $AITuberKit -Name 'aituber-kit'

Write-Host ''
Write-Host "Done. Upstream copies are in $Root and are gitignored."
