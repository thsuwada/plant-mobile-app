# Plant Mobile App - Complete Setup Guide

## Overview
This is a Flutter mobile app with a Node.js backend API connected to MySQL database. All plant data, users, and requests are stored in MySQL and accessed through the REST API.

## Architecture
```
[Flutter App (on Chrome)] <-> [Node.js Backend API] <-> [MySQL Database]
```

## Prerequisites

### Required:
1. **MySQL Server** - Already set up with `plant_mobile_app` database
   - Running on localhost:3306
   - User: root, Password: (blank)

2. **Node.js** - Required for backend API
   - Download from https://nodejs.org/ (LTS version recommended)
   - Or install via:
     - `winget install OpenJS.NodeJS`
     - `choco install nodejs` (if Chocolatey installed)

3. **Flutter SDK** - Already installed

## Step 1: Verify MySQL Database

Check that the database was created successfully:

```bash
"C:\Program Files\MySQL\MySQL Workbench 8.0 CE\mysql.exe" -u root plant_mobile_app -e "SELECT COUNT(*) FROM users; SELECT COUNT(*) FROM plants;"
```

Should show 2 users and 5 plants.

## Step 2: Install and Start Backend API

### Option A: Automatic (PowerShell)
```powershell
cd "c:\Work Bench\flutter\plant_mobile_app"
.\setup_backend.ps1
```

This will:
1. Check if Node.js is installed
2. Install npm dependencies
3. Start the backend server on http://localhost:3000

### Option B: Manual Setup
```bash
cd backend
npm install
npm start
```

### Verify Backend is Running
Open http://localhost:3000/api/health in your browser. Should show:
```json
{"status":"Server is running"}
```

## Step 3: Run Flutter App on Chrome

In a **new terminal/PowerShell window** (keep backend running):

```bash
cd "c:\Work Bench\flutter\plant_mobile_app"
flutter clean
flutter pub get
flutter run -d chrome
```

The app will automatically connect to the backend API and load data from MySQL.

## Step 4: Login and Explore

Use test credentials:

**Regular User:**
- Email: `user@example.com`
- Password: `password123`

**Admin User:**
- Email: `admin@example.com`
- Password: `admin123`

## Database Schema

### Users Table
```sql
users (id, email, password, name, is_admin, created_at)
- Sample: user@example.com (password123)
- Sample: admin@example.com (admin123)
```

### Plants Table
```sql
plants (id, name, species, description, watering_frequency, latitude, longitude, image_url)
- 5 sample plants with locations in San Francisco area
```

### Plant Requests Table
```sql
plant_requests (id, plant_name, description, status, user_id, request_date)
- 3 sample requests
```

### Reviews Table
```sql
reviews (id, plant_id, user_id, rating, comment, review_date)
- 5 sample reviews
```

## API Endpoints

All endpoints are accessed at `http://localhost:3000/api/`

### Authentication
- `POST /auth/login` - Login with email/password
- `POST /auth/register` - Create new user account

### Plants
- `GET /plants` - Get all plants
- `GET /plants/:id` - Get plant details
- `GET /plants/:id/reviews` - Get reviews for a plant

### Requests
- `GET /requests` - Get all requests
- `POST /requests` - Create new plant request

### Reviews
- `GET /reviews` - Get all reviews
- `POST /reviews` - Create new review

## Troubleshooting

### Backend won't start
1. Verify MySQL is running
2. Check that Node.js is installed: `node --version`
3. Check .env file has correct database credentials
4. Try deleting `node_modules` folder and running `npm install` again

### App can't connect to backend
1. Verify backend is running on http://localhost:3000/api/health
2. Check that Flutter app is pointing to `http://localhost:3000/api`
3. Make sure both backend and app are on the same machine or network
4. Check browser console (F12) for CORS errors

### No data shows in app
1. Verify database has sample data:
   ```bash
   mysql -u root plant_mobile_app -e "SELECT * FROM users; SELECT * FROM plants;"
   ```
2. Check backend logs for errors (check terminal where backend is running)
3. Try logging in with credentials again

### Database connection error
1. Check MySQL is running: `mysql -u root -e "SELECT 1;"`
2. Verify credentials in backend/.env
3. Check that `plant_mobile_app` database exists

## File Structure

```
plant_mobile_app/
├── lib/
│   ├── main.dart (Flutter app code)
│   └── services/
│       └── mysql_database.dart (MySQL service - not used when running API)
├── backend/
│   ├── server.js (Express API server)
│   ├── db.js (MySQL connection pool)
│   ├── .env (Database credentials)
│   ├── package.json (Node.js dependencies)
│   └── routes/
│       ├── auth.js (Login/register)
│       ├── plants.js (Plant endpoints)
│       ├── requests.js (Request endpoints)
│       └── reviews.js (Review endpoints)
├── setup_database.sql (MySQL schema and sample data)
├── setup_db.bat (Database setup batch file)
└── setup_backend.ps1 (Backend setup PowerShell script)
```

## Features

✅ User Authentication (Login/Register)
✅ Browse Plant Catalog with Google Maps
✅ Search plants by location
✅ Submit plant care requests
✅ Leave reviews and ratings
✅ Admin dashboard (admin users only)
✅ Real-time data from MySQL database
✅ Multi-user support

## Next Steps

1. Ensure MySQL is running
2. Start backend API with `setup_backend.ps1`
3. Run Flutter app with `flutter run -d chrome`
4. Login and explore the app
5. Check backend terminal for API activity logs

## Support

If you encounter issues:
1. Check terminal/console output for error messages
2. Verify all services are running (MySQL, Node.js backend)
3. Ensure correct credentials in .env file
4. Check database connectivity: `mysql -u root plant_mobile_app -e "SELECT 1;"`
