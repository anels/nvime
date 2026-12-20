#Requires -Version 5.1

$ErrorActionPreference = "Stop"

$sourcedir = $PSScriptRoot
$nvimdir = Join-Path $env:LOCALAPPDATA "nvim"
$backupdir = Join-Path $env:LOCALAPPDATA "nvim_backup"

if (-not (Get-Command nvim -ErrorAction SilentlyContinue)) {
    Write-Error "Neovim (nvim) is not installed or not in PATH."
    exit 1
}

if ($nvimdir.TrimEnd('\') -ieq $sourcedir.TrimEnd('\')) {
    Write-Error "The Neovim config directory is this repository ($sourcedir). Move the repository elsewhere before running this script."
    exit 1
}

Clear-Host
Write-Host -ForegroundColor Green "Installing nvime for Neovim on Windows........"

Write-Host -ForegroundColor Green "1. Creating backup for current Neovim configuration..."
if (Test-Path $nvimdir) {
    $item = Get-Item $nvimdir -Force
    if ($item.LinkType) {
        # Junction or symlink: remove only the link, never its target contents.
        Write-Host "  --> Removing existing link at $nvimdir"
        $item.Delete()
    } else {
        if (Test-Path $backupdir) {
            Remove-Item $backupdir -Recurse -Force
        }
        New-Item -ItemType Directory -Force -Path $backupdir | Out-Null
        Copy-Item $nvimdir (Join-Path $backupdir "nvim") -Recurse -Force
        $backup_name = "nvimbackup_$(Get-Date -Format 'yyyyMMdd-HHmmss').zip"
        Write-Host "  --> Compressing backup files into $backup_name ..."
        Compress-Archive -Path (Join-Path $backupdir "nvim") -DestinationPath (Join-Path $env:LOCALAPPDATA $backup_name) -Force
        Remove-Item $backupdir -Recurse -Force
        Remove-Item $nvimdir -Recurse -Force
    }
}

Write-Host -ForegroundColor Green "2. Creating junction link for Neovim..."
New-Item -Path $nvimdir -ItemType Junction -Value $sourcedir | Out-Null

Write-Host -ForegroundColor Green "3. Initializing lazy.nvim..."
Write-Host -ForegroundColor Yellow "Please open Neovim manually to let lazy.nvim download and install the plugins."

Write-Host -ForegroundColor Green "nvime has been successfully linked. Let's vimming!"
