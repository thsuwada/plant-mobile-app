# Plant Care App — Complete Deployment Guide

This guide covers **everything** from deploying the Node.js backend + MySQL on **Railway** to building an **Android APK** and sharing it on **Google Drive**.

---

## What You Will Deploy

| Component | Where | Purpose |
|-----------|-------|---------|
| MySQL database | Railway | Stores users, plants, requests, reviews |
| Node.js API | Railway | REST API for the mobile app |
| Android APK | Google Drive | Installable app file users download |

> **Note:** You wrote "ADK" — for Android, the installable file is an **APK** (Android Package). Users download the `.apk` from Google Drive and install it on their phone. No Google Play Store required.

---

## Part 1 — Deploy Backend + MySQL to Railway

### Prerequisites

- [Railway account](https://railway.app) (free tier works to start)
- [GitHub account](https://github.com) (recommended) OR Railway CLI
- This project on your computer

### Step 1: Push Code to GitHub (Recommended)

1. Create a new GitHub repository (e.g. `plant-mobile-app`).
2. Push this project:

```powershell
cd "c:\Work Bench\flutter\plant_mobile_app"
git init
git add .
git commit -m "Prepare for Railway and Android deployment"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/plant-mobile-app.git
git push -u origin main
```

### Step 2: Create Railway Project

1. Go to [railway.app](https://railway.app) → **New Project**
2. Choose **Deploy from GitHub repo** → select your repository
3. Railway creates a service — we need to configure it for the **backend folder**

### Step 3: Add MySQL Database on Railway

1. In your Railway project, click **+ New**
2. Select **Database** → **Add MySQL**  
   (If MySQL is not listed, search templates for "MySQL" or use **Empty Service** + Docker MySQL — see [Alternative MySQL](#alternative-mysql-on-railway))
3. Wait until MySQL shows **Active**

Railway creates these variables automatically:
- `MYSQLHOST`
- `MYSQLPORT`
- `MYSQLUSER`
- `MYSQLPASSWORD`
- `MYSQLDATABASE`

### Step 4: Configure the Node.js Backend Service

1. Click your **backend/API service** (from GitHub deploy)
2. Go to **Settings** → **Root Directory** → set to: `backend`
3. Go to **Settings** → **Build** → Builder: **Dockerfile** (uses `backend/Dockerfile`)
4. Go to **Variables** tab and add:

| Variable | Value |
|----------|-------|
| `JWT_SECRET` | A long random string (e.g. `my-super-secret-jwt-key-2024-plant-app`) |
| `NODE_ENV` | `production` |

5. **Link MySQL to backend:**
   - Open backend service → **Variables**
   - Click **+ New Variable** → **Add Reference**
   - Select your MySQL service → add all `MYSQL*` variables

6. Go to **Settings** → **Networking** → **Generate Domain**  
   Copy your public URL, e.g. `https://plant-care-api-production.up.railway.app`

### Step 5: Deploy and Verify

1. Click **Deploy** (or push to GitHub to trigger auto-deploy)
2. Check **Deployments** → logs should show:
   ```
   Database initialized successfully
   Server running on port XXXX
   ```
3. Test in browser:
   - `https://YOUR-DOMAIN.up.railway.app/api/health`  
     Expected: `{"status":"Server is running"}`
   - `https://YOUR-DOMAIN.up.railway.app/api/plants`  
     Expected: JSON array of plants

### Default Login Credentials (Seeded Automatically)

| Role | Email | Password |
|------|-------|----------|
| User | `user@example.com` | `password123` |
| Admin | `admin@example.com` | `password123` |

> Change these passwords in production by updating the database or adding a password-change feature.

### Alternative MySQL on Railway

If Railway does not show MySQL in your region/plan:

1. Use **PlanetScale** (free MySQL) or **Aiven MySQL**
2. Set these variables on the backend service manually:
   - `DB_HOST`
   - `DB_PORT`
   - `DB_USER`
   - `DB_PASSWORD`
   - `DB_NAME`

The backend `db.js` supports both Railway `MYSQL*` variables and generic `DB_*` variables.

---

## Part 2 — Build Android APK (Installable File)

### Prerequisites on Your PC

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed
- Android SDK (via Android Studio)
- Run once: `flutter doctor` (fix any Android toolchain issues)

### Step 1: Set Your Railway API URL

Edit `publish/api_url.txt` and replace the placeholder:

```
API_BASE_URL=https://YOUR-ACTUAL-DOMAIN.up.railway.app/api
```

Example:
```
https://plant-care-api-production.up.railway.app/api
```

> Must include `/api` at the end. Must use `https://` for Railway.

### Step 2: Build the APK

**Windows (PowerShell):**
```powershell
cd "c:\Work Bench\flutter\plant_mobile_app"
.\publish\build_apk.ps1
```

**Mac/Linux:**
```bash
cd plant_mobile_app
bash publish/build_apk.sh
```

**Manual build:**
```powershell
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR-DOMAIN.up.railway.app/api
```

### Step 3: Find Your APK

After a successful build:

```
publish/PlantCareApp-release.apk
```

This file can be installed on Android phones.

### Can Users Install the APK?

**Yes.** An APK is the standard Android install file. Users do **not** need Google Play. They:

1. Download `PlantCareApp-release.apk` from your Google Drive link
2. Open the file on their Android phone
3. Allow **Install from unknown sources** when prompted
4. Tap **Install**

Works on Android 5.0+ (API 21+). The app requires internet to connect to your Railway MySQL-backed API.

---

## Part 3 — Share APK on Google Drive

1. Go to [Google Drive](https://drive.google.com)
2. Click **New** → **File upload**
3. Upload `publish/PlantCareApp-release.apk`
4. Right-click the file → **Share**
5. Set access to **Anyone with the link** → **Viewer**
6. Copy the link and send to users

### Optional: Rename for clarity

Rename before upload to: `PlantCareApp-v1.0.apk`

### Tell Users How to Install

Share this with your download link (also see `MOBILE_INSTALL_GUIDE.md`):

1. Download the APK on your Android phone
2. Open **Files** or **Downloads** → tap the APK
3. If blocked: **Settings** → **Security** → enable **Install unknown apps** for your browser/Files app
4. Tap **Install** → **Open**
5. Login with `user@example.com` / `password123`

---

## Part 4 — File Reference (Publish Files Created)

```
backend/
├── Dockerfile              # Railway Docker build
├── railway.toml            # Railway deploy config
├── railway.json            # Railway schema config
├── .env.example            # Environment template
├── .dockerignore
├── scripts/
│   └── init-database.js    # Auto-creates tables + seed data on Railway
└── server.js               # Starts API + runs DB init

publish/
├── api_url.txt             # YOUR Railway URL (edit before building APK)
├── build_apk.ps1           # Windows build script
├── build_apk.sh            # Mac/Linux build script
└── PlantCareApp-release.apk  # (created after build)

lib/config/
└── api_config.dart         # App reads API URL from build flag

DEPLOYMENT_GUIDE.md         # This file
RAILWAY_DEPLOYMENT.md       # Railway-only quick reference
MOBILE_INSTALL_GUIDE.md     # End-user install instructions
```

---

## Part 5 — Troubleshooting

### Railway: "Database initialization failed"

- Ensure MySQL service is **Active**
- Verify `MYSQL*` variables are **referenced** on the backend service
- Check MySQL and backend are in the **same Railway project**

### Railway: Health check failing

- Open deployment logs for errors
- Confirm `/api/health` returns JSON
- Increase health check timeout in `railway.toml` if needed

### APK: App shows no plants / login fails

- Verify `publish/api_url.txt` has the correct Railway URL with `/api`
- Rebuild APK after changing the URL
- Test API in phone browser: `https://YOUR-DOMAIN.up.railway.app/api/health`

### APK: "App not installed"

- Enable **Install unknown apps** for the app used to open the APK
- Ensure enough storage space
- Uninstall any older version with a different signature first

### Android emulator vs physical device

- Emulator uses `10.0.2.2` for localhost (default in `api_config.dart`)
- Physical devices must use the Railway HTTPS URL in the built APK

---

## Part 6 — Update Workflow

When you change the backend:
1. Push to GitHub → Railway auto-redeploys

When you change the Flutter app or API URL:
1. Update `publish/api_url.txt` if URL changed
2. Run `.\publish\build_apk.ps1`
3. Upload new APK to Google Drive
4. Share updated link

---

## Quick Checklist

- [ ] GitHub repo created and code pushed
- [ ] Railway project created
- [ ] MySQL added on Railway
- [ ] Backend root directory set to `backend`
- [ ] `JWT_SECRET` set on backend
- [ ] MySQL variables linked to backend
- [ ] Public domain generated
- [ ] `/api/health` works in browser
- [ ] `publish/api_url.txt` updated with Railway URL
- [ ] APK built successfully
- [ ] APK uploaded to Google Drive
- [ ] Install tested on Android phone

---

## Support Files

- **Railway only:** [RAILWAY_DEPLOYMENT.md](./RAILWAY_DEPLOYMENT.md)
- **End users:** [MOBILE_INSTALL_GUIDE.md](./MOBILE_INSTALL_GUIDE.md)
