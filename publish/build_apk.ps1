# Plant Care App - Build Android APK for Google Drive sharing
# Run from project root: .\publish\build_apk.ps1

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $ProjectRoot

# Read API URL from publish/api_url.txt (first non-comment line)
$ApiUrlFile = Join-Path $ProjectRoot "publish\api_url.txt"
$ApiUrl = "https://YOUR-RAILWAY-APP.up.railway.app/api"

if (Test-Path $ApiUrlFile) {
    $lines = Get-Content $ApiUrlFile | Where-Object { $_ -notmatch '^\s*#' -and $_.Trim() -ne '' }
    if ($lines.Count -gt 0) {
        $ApiUrl = $lines[0].Trim()
    }
}

if ($ApiUrl -match 'YOUR-RAILWAY-APP') {
    Write-Host ""
    Write-Host "WARNING: Update publish/api_url.txt with your Railway URL before building." -ForegroundColor Yellow
    Write-Host "Example: https://plant-care-api-production.up.railway.app/api" -ForegroundColor Yellow
    Write-Host ""
}

Write-Host "Building release APK with API: $ApiUrl" -ForegroundColor Cyan

flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=$ApiUrl

$ApkSource = Join-Path $ProjectRoot "build\app\outputs\flutter-apk\app-release.apk"
$PublishDir = Join-Path $ProjectRoot "publish"
$ApkDest = Join-Path $PublishDir "PlantCareApp-release.apk"

if (-not (Test-Path $PublishDir)) {
    New-Item -ItemType Directory -Path $PublishDir | Out-Null
}

if (Test-Path $ApkSource) {
    Copy-Item $ApkSource $ApkDest -Force
    Write-Host ""
    Write-Host "SUCCESS! APK ready for Google Drive:" -ForegroundColor Green
    Write-Host $ApkDest
    Write-Host ""
    Write-Host "Upload PlantCareApp-release.apk to Google Drive and share the link." -ForegroundColor Green
} else {
    Write-Host "Build failed - APK not found at $ApkSource" -ForegroundColor Red
    exit 1
}
