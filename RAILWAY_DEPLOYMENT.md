# Railway Deployment — Quick Reference

Deploy the **Node.js backend** and **MySQL database** for Plant Care App.

## 1. Create Railway Project

1. [railway.app](https://railway.app) → **New Project**
2. **Deploy from GitHub repo** (recommended)

## 2. Add MySQL

**+ New** → **Database** → **Add MySQL**

Wait for status: **Active**

## 3. Configure Backend Service

| Setting | Value |
|---------|-------|
| Root Directory | `backend` |
| Builder | Dockerfile |

### Environment Variables

| Name | Value |
|------|-------|
| `JWT_SECRET` | Random secret string |
| `NODE_ENV` | `production` |

**Link MySQL:** Variables → **Add Reference** → select MySQL → add all `MYSQL*` vars.

## 4. Public URL

Settings → Networking → **Generate Domain**

Example: `https://plant-care-api-production.up.railway.app`

## 5. Verify

```
GET https://YOUR-DOMAIN.up.railway.app/api/health
GET https://YOUR-DOMAIN.up.railway.app/api/plants
```

## 6. Database Auto-Setup

On first deploy, `scripts/init-database.js` runs automatically and:

- Creates all tables (`users`, `plants`, `plant_requests`, `reviews`)
- Seeds sample users and plants if empty

**Default logins:**
- User: `user@example.com` / `password123`
- Admin: `admin@example.com` / `password123`

## Deploy Without GitHub (Railway CLI)

```powershell
npm i -g @railway/cli
railway login
cd backend
railway init
railway add --database mysql
railway up
railway domain
```

## Files Used by Railway

```
backend/
├── Dockerfile
├── railway.toml
├── railway.json
├── server.js
├── db.js
└── scripts/init-database.js
```

## Next Step

Update `publish/api_url.txt` with your Railway URL, then build the APK:

```powershell
.\publish\build_apk.ps1
```

See [DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md) for the full walkthrough.
