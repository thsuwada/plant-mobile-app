# Publish Folder

Build and distribute the Android APK from here.

## Before Building

1. Deploy backend to Railway (see `../DEPLOYMENT_GUIDE.md`)
2. Edit `api_url.txt` with your Railway URL:
   ```
   https://your-app.up.railway.app/api
   ```

## Build APK

**Windows:**
```powershell
.\publish\build_apk.ps1
```

**Mac/Linux:**
```bash
bash publish/build_apk.sh
```

## Output

After build:
```
publish/PlantCareApp-release.apk
```

Upload this file to Google Drive and share the link.

## User Install Guide

Send `../MOBILE_INSTALL_GUIDE.md` to people who download the app.
