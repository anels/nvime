#Requires -RunAsAdministrator

$sourcedir = $PWD
$nvimdir = Join-Path $env:LOCALAPPDATA "nvim"
$backupdir = Join-Path $env:LOCALAPPDATA "nvim_backup"

Clear-Host
Write-Host -ForegroundColor Green "Installing nvime for Neovim on Windows........"

Write-Host -ForegroundColor Green "1. Creating backup for current Neovim configuration..."
if (Test-Path $backupdir) {
    Remove-Item $backupdir -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $backupdir | Out-Null

if (Test-Path $nvimdir) {
    Copy-Item $nvimdir (Join-Path $backupdir "nvim") -Recurse -Force
    Remove-Item $nvimdir -Recurse -Force
}

$backup_name = "nvimbackup_$(Get-Date -Format 'yyyyMMdd-HHmmss').zip"
if (Test-Path $backupdir\nvim) {
    Write-Host "  --> Compressing backup files into $backup_name ..."
    Compress-Archive -Path $backupdir\nvim -DestinationPath (Join-Path $env:LOCALAPPDATA $backup_name) -Force
    Remove-Item $backupdir -Recurse -Force
}

Write-Host -ForegroundColor Green "2. Creating junction link for Neovim..."
New-Item -Path $nvimdir -ItemType Junction -Value $sourcedir | Out-Null

Write-Host -ForegroundColor Green "3. Initializing lazy.nvim..."
Write-Host -ForegroundColor Yellow "Please open Neovim manually to let lazy.nvim download and install the plugins."

Write-Host -ForegroundColor Green "nvime has been successfully linked. Let's vimming!"
