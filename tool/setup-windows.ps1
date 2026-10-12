# Tutor App (FYP) - Windows setup script
# Run: powershell -ExecutionPolicy Bypass -File .\setup-windows.ps1
# What it does: installs Git, Android Studio, VS Code, downloads the Flutter
# SDK to C:\src\flutter, and adds it to your PATH.

$ErrorActionPreference = "Stop"

Write-Host "=== Step 1/4: Checking winget ===" -ForegroundColor Cyan
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget was not found. Install 'App Installer' from the Microsoft Store, then run this script again." -ForegroundColor Red
    exit 1
}

Write-Host "=== Step 2/4: Installing Git, Android Studio, VS Code ===" -ForegroundColor Cyan
Write-Host "(This takes a while - grab a coffee.)" -ForegroundColor Gray
winget install --id Git.Git -e --silent --accept-source-agreements --accept-package-agreements
winget install --id Google.AndroidStudio -e --silent --accept-source-agreements --accept-package-agreements
winget install --id Microsoft.VisualStudioCode -e --silent --accept-source-agreements --accept-package-agreements

Write-Host "=== Step 3/4: Downloading Flutter SDK ===" -ForegroundColor Cyan
$flutterDir = "C:\src\flutter"
if (Test-Path $flutterDir) {
    Write-Host "Flutter already exists at $flutterDir - skipping download." -ForegroundColor Yellow
} else {
    New-Item -ItemType Directory -Force -Path "C:\src" | Out-Null
    Write-Host "Finding the latest stable Flutter release..." -ForegroundColor Gray
    $releases = Invoke-RestMethod "https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json"
    $stable = $releases.releases | Where-Object { $_.channel -eq "stable" } | Select-Object -First 1
    $url = "https://storage.googleapis.com/flutter_infra_release/releases/" + $stable.archive
    $zip = "$env:TEMP\flutter_sdk.zip"
    Write-Host "Downloading Flutter $($stable.version) (about 1 GB)..." -ForegroundColor Gray
    Invoke-WebRequest -Uri $url -OutFile $zip
    Write-Host "Extracting to C:\src ..." -ForegroundColor Gray
    Expand-Archive -Path $zip -DestinationPath "C:\src" -Force
    Remove-Item $zip
    Write-Host "Flutter SDK ready at $flutterDir" -ForegroundColor Green
}

Write-Host "=== Step 4/4: Adding Flutter to PATH ===" -ForegroundColor Cyan
$bin = "C:\src\flutter\bin"
$path = [Environment]::GetEnvironmentVariable("Path", "User")
if ($path -notlike "*$bin*") {
    [Environment]::SetEnvironmentVariable("Path", "$path;$bin", "User")
    Write-Host "Added to PATH." -ForegroundColor Green
} else {
    Write-Host "Already on PATH." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "============================= DONE =============================" -ForegroundColor Green
Write-Host "Now do these 3 small things:" -ForegroundColor Green
Write-Host "  1. Close this window and open a NEW terminal."
Write-Host "  2. Run:  flutter doctor"
Write-Host "     Then:  flutter doctor --android-licenses   (press y when asked)"
Write-Host "  3. Open VS Code, go to Extensions, install 'Flutter' and 'Dart'."
Write-Host ""
Write-Host "Verify it worked with:" -ForegroundColor Green
Write-Host "  flutter create --org com.example demo_app"
Write-Host "  cd demo_app"
Write-Host "  flutter run"
Write-Host "If the demo counter app launches, your setup is complete."
