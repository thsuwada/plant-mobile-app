#!/bin/bash
# Plant Care App - Build Android APK for Google Drive sharing
# Run from project root: bash publish/build_apk.sh

set -e

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"

API_URL="https://YOUR-RAILWAY-APP.up.railway.app/api"
API_URL_FILE="$PROJECT_ROOT/publish/api_url.txt"

if [ -f "$API_URL_FILE" ]; then
  LINE=$(grep -v '^\s*#' "$API_URL_FILE" | grep -v '^\s*$' | head -n 1)
  if [ -n "$LINE" ]; then
    API_URL=$(echo "$LINE" | tr -d '\r')
  fi
fi

if echo "$API_URL" | grep -q 'YOUR-RAILWAY-APP'; then
  echo ""
  echo "WARNING: Update publish/api_url.txt with your Railway URL before building."
  echo "Example: https://plant-care-api-production.up.railway.app/api"
  echo ""
fi

echo "Building release APK with API: $API_URL"

flutter pub get
flutter build apk --release --dart-define=API_BASE_URL="$API_URL"

APK_SOURCE="$PROJECT_ROOT/build/app/outputs/flutter-apk/app-release.apk"
APK_DEST="$PROJECT_ROOT/publish/PlantCareApp-release.apk"

mkdir -p "$PROJECT_ROOT/publish"

if [ -f "$APK_SOURCE" ]; then
  cp "$APK_SOURCE" "$APK_DEST"
  echo ""
  echo "SUCCESS! APK ready for Google Drive:"
  echo "$APK_DEST"
  echo ""
  echo "Upload PlantCareApp-release.apk to Google Drive and share the link."
else
  echo "Build failed - APK not found"
  exit 1
fi
