# 🚀 PLANT MOBILE APP - COMPLETE SETUP (MySQL + Node.js + Flutter)

## ✅ Everything is Ready!

Your application is fully set up with:
- ✅ MySQL database schema (with sample data)
- ✅ Node.js Express backend API
- ✅ Flutter app with HTTP integration
- ✅ Automatic setup script

---

## 🎯 QUICK START (3 STEPS)

### Step 1: Create Database
**Option A - Automatic (Easiest):**
```
Double-click: setup.bat
Wait for completion
```

**Option B - Manual:**
```
1. Open MySQL Command Prompt: mysql -u root
2. Copy-paste entire content from: setup_database.sql
3. Verify: SHOW TABLES; SHOW DATABASES;
```

### Step 2: Start Backend Server
```bash
# Terminal 1
cd backend
npm start

# Expected:
# ✓ Server running on http://localhost:3000
# ✓ Connected to MySQL database
```

### Step 3: Run Flutter App
```bash
# Terminal 2
flutter run -d chrome

# Login with:
# Email: user@example.com
# Password: password123
```

---

## 📋 SYSTEM REQUIREMENTS

- MySQL running on localhost (port 3306)
- Root user with **blank password** (as you have now)
- Node.js v14+ installed
- Flutter installed
- Chrome browser

---

## 🗄️ DATABASE STRUCTURE

**Location:** `plant_mobile_app` database on MySQL

**Tables:**
1. **users** - User accounts
   - email, password, name, is_admin role
   
2. **plants** - Plant catalog
   - name, species, description, coordinates (latitude/longitude)
   
3. **plant_requests** - User requests
   - plant_name, description, status, user reference
   
4. **reviews** - User reviews
   - rating (1-5), comment, plant & user references

---

## 🔌 BACKEND API

**Base URL:** `http://localhost:3000/api`

**Endpoints:**

```
Auth:
  POST   /auth/login          - Login user
  POST   /auth/register       - Create account
  GET    /auth/me             - Get current user

Plants:
  GET    /plants              - All plants
  GET    /plants/:id          - Plant details
  POST   /plants              - Create (admin)
  PUT    /plants/:id          - Update (admin)
  DELETE /plants/:id          - Delete (admin)

Requests:
  GET    /requests            - All requests
  POST   /requests            - Create request
  PUT    /requests/:id        - Update status
  DELETE /requests/:id        - Delete

Reviews:
  GET    /reviews             - All reviews
  GET    /reviews/plant/:id   - Plant reviews
  POST   /reviews             - Create review
  DELETE /reviews/:id         - Delete
```

---

## 🔐 Test Credentials

After setup, use these to login:

```
USER ACCOUNT:
  Email: user@example.com
  Password: password123

ADMIN ACCOUNT:
  Email: admin@example.com
  Password: admin123
```

---

## 📱 Flutter App Features

✅ User authentication (login/register)
✅ View plants from database
✅ Plant details with coordinates
✅ Interactive map with markers
✅ User reviews and ratings
✅ Create plant requests
✅ Request status tracking
✅ User profile

---

## 🛠️ TROUBLESHOOTING

### "MySQL not found"
→ Install MySQL from mysql.com
→ Or provide your MySQL installation path

### "Port 3000 already in use"
→ Run: `taskkill /PID <process_id> /F`
→ Or change PORT in `backend/.env`

### "Cannot connect to MySQL"
→ Make sure MySQL service is running
→ Check root password is blank
→ Verify: `mysql -u root`

### "npm ERR! not found"
→ Install Node.js from nodejs.org

### "App shows fallback sample data"
→ Backend not running: do `npm start` in backend folder
→ Check backend logs for errors
→ Verify http://localhost:3000/api/plants works in browser

### Flutter app can't reach backend
→ Make sure backend is running first
→ Check API URL in lib/main.dart is `http://localhost:3000/api`
→ Test in browser: http://localhost:3000/api/plants

---

## 📂 PROJECT STRUCTURE

```
plant_mobile_app/
├── lib/
│   ├── main.dart              ← Flutter app (HTTP integrated)
│   └── services/
│       └── database_service.dart  ← Local database (optional)
│
├── backend/
│   ├── server.js              ← Express API
│   ├── db.js                  ← MySQL connection
│   ├── .env                   ← Config (DB_PASSWORD is blank)
│   ├── package.json           ← Node dependencies
│   ├── routes/
│   │   ├── auth.js
│   │   ├── plants.js
│   │   ├── requests.js
│   │   └── reviews.js
│   ├── database.sql           ← Database schema
│   └── SETUP.md
│
├── pubspec.yaml               ← Flutter packages
├── setup.bat                  ← Automatic setup script
├── setup_database.sql         ← Database creation SQL
├── START_HERE.txt             ← Quick start guide
└── README.md

```

---

## 🔄 DATA FLOW

```
User opens Flutter app
         ↓
Enters login credentials
         ↓
HTTP POST to http://localhost:3000/api/auth/login
         ↓
Express receives request
         ↓
Query MySQL users table
         ↓
Verify password → Generate JWT token
         ↓
Send token + user data back to app
         ↓
App stores token
         ↓
User sees plants from database
         ↓
HTTP GET to http://localhost:3000/api/plants
         ↓
Express queries MySQL plants table
         ↓
Send JSON response
         ↓
App displays on map/list
         ↓
Click plant → GET /api/plants/:id
         ↓
App shows details with MySQL data
```

---

## ✨ WHAT'S WORKING

✅ **Authentication:** Login with MySQL user table
✅ **Plants:** Loaded from `plants` table
✅ **Map:** Shows 5 sample plants with coordinates
✅ **Reviews:** From `reviews` table
✅ **Requests:** Saved to `plant_requests` table
✅ **API:** Full REST API with error handling
✅ **Database:** Persistent storage

---

## 📊 SAMPLE DATA (Pre-loaded)

**Plants:**
1. Rose (Rosa spp.) - 37.7749, -122.4194
2. Tulip (Tulipa spp.) - 37.7749, -122.4294
3. Sunflower (Helianthus annuus) - 37.7849, -122.4194
4. Cactus (Cactaceae) - 37.7949, -122.4094
5. Fern (Polystichum) - 37.7649, -122.4294

**Users:**
- user@example.com (regular user)
- admin@example.com (admin)

**Requests & Reviews:** Pre-loaded for testing

---

## 🚀 DEPLOYMENT CHECKLIST

- [ ] MySQL database created
- [ ] `setup.bat` ran successfully
- [ ] Backend starts with `npm start`
- [ ] http://localhost:3000/api/plants returns data
- [ ] Flutter app runs `flutter run -d chrome`
- [ ] Can login with credentials
- [ ] Plants load from database
- [ ] Map displays correctly
- [ ] Can create new request
- [ ] Can add review
- [ ] All data persists after refresh

---

## 🎓 ARCHITECTURE EXPLANATION

### Why Node.js Backend?
✅ **Security** - Database credentials hidden
✅ **Performance** - Connection pooling
✅ **Scalability** - Can run on server
✅ **Separation** - Frontend/backend independent
✅ **Production-ready** - Industry standard

### Why Not Direct Dart-MySQL?
❌ Exposes database credentials in app code
❌ Security risk for production
❌ Hard to scale
❌ Mobile platforms don't support MySQL directly
❌ Web adds complexity

### Why this Approach?
✅ **Local Development:** App ↔ Backend ↔ MySQL (all on PC)
✅ **Production Ready:** Can move backend to server, app stays same
✅ **Mobile Ready:** Works on Android/iOS too
✅ **Industry Standard:** Used by professional apps

---

## 📞 HELP

**Check Terminal Output:** Most errors are explained there
**Read Setup Logs:** `setup.bat` shows what's happening
**Test Endpoints:** Use browser to test: http://localhost:3000/api/plants
**Verify Database:** Use MySQL Workbench to see tables

---

## ✅ YOU'RE ALL SET!

Everything is configured and ready to go. Follow the 3 quick steps above to:
1. Create database
2. Start backend
3. Run app

**Questions?** Check START_HERE.txt for quick reference.

---

**Happy Planting!** 🌿
