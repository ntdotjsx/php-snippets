$ErrorActionPreference = "Stop"

$repo = "ntdotjsx/php-snippets"
$url = "https://raw.githubusercontent.com/$repo/main/php.json"

$snippetDir = Join-Path $env:APPDATA "Code\User\snippets"
$snippetFile = Join-Path $snippetDir "php.json"
$tempFile = Join-Path $snippetDir "php.download.tmp"

Write-Host "PHP Snippets Installer" -ForegroundColor Cyan

try {
    New-Item -ItemType Directory -Path $snippetDir -Force | Out-Null

    Write-Host "Downloading PHP snippets..."

    Invoke-WebRequest -Uri $url -OutFile $tempFile -UseBasicParsing

    # Validate JSON before installing
    Get-Content $tempFile -Raw | ConvertFrom-Json | Out-Null

    # Backup existing snippets
    if (Test-Path $snippetFile) {
        $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
        $backup = "$snippetFile.$timestamp.bak"

        Copy-Item $snippetFile $backup

        Write-Host "Backup: $backup" -ForegroundColor Yellow
    }

    Move-Item $tempFile $snippetFile -Force

    Write-Host ""
    Write-Host "Installation successful!" -ForegroundColor Green
    Write-Host "Location: $snippetFile"
    Write-Host "Reload VS Code to use PHP snippets."

} catch {
    Write-Host "Installation failed: $_" -ForegroundColor Red
} finally {
    if (Test-Path $tempFile) {
        Remove-Item $tempFile -Force
    }
}
