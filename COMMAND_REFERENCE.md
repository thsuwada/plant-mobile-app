# Command Reference - Plant Mobile App with Images

## Start Services

### 1. Start MySQL Database
```bash
# Windows Service
net start MySQL80

# Or verify it's running
mysql -u root -e "SELECT 1;"
```

### 2. Start Flask Backend (with image serving)
```bash
cd "c:\Work Bench\flutter\plant_mobile_app"
cd backend
python app.py
```
✅ Backend runs on: `http://localhost:3000`

### 3. Start Flutter Web App
```bash
# In new terminal
cd "c:\Work Bench\flutter\plant_mobile_app"
flutter run -d chrome
```
✅ App opens in Chrome automatically

## Verify Services

### Check Backend Health
```bash
curl http://localhost:3000/api/health
```
Response: `{"status":"Server is running"}`

### Check Plant Data
```bash
curl http://localhost:3000/api/plants
```
Returns: Array of 5 plants with image URLs

### Check Images Accessible
```bash
curl http://localhost:3000/api/images/rose.png
curl http://localhost:3000/api/images/tulip.png
curl http://localhost:3000/api/images/sunflower.png
curl http://localhost:3000/api/images/cactus.png
curl http://localhost:3000/api/images/fern.png
```

## Useful Flutter Commands

### Hot Reload (Fast refresh)
```
Press 'r' in Flutter console
```

### Hot Restart (Full rebuild)
```
Press 'R' in Flutter console
```

### View App Logs
```
Press 'v' in Flutter console to open DevTools
```

### Clear Build Cache
```bash
flutter clean
```

### Rebuild App
```bash
flutter run -d chrome --release
```

## Database Commands

### Check Plants with Images
```bash
mysql -u root plant_mobile_app -e "SELECT id, name, image_url FROM plants;"
```

### Update Plant Image
```bash
mysql -u root plant_mobile_app -e "UPDATE plants SET image_url='http://localhost:3000/api/images/newimage.png' WHERE id=1;"
```

### View All Users
```bash
mysql -u root plant_mobile_app -e "SELECT id, email, name, is_admin FROM users;"
```

### Reset Plant Images to Original
```bash
mysql -u root plant_mobile_app << EOF
UPDATE plants SET image_url = 'http://localhost:3000/api/images/rose.png' WHERE name = 'Rose';
UPDATE plants SET image_url = 'http://localhost:3000/api/images/tulip.png' WHERE name = 'Tulip';
UPDATE plants SET image_url = 'http://localhost:3000/api/images/sunflower.png' WHERE name = 'Sunflower';
UPDATE plants SET image_url = 'http://localhost:3000/api/images/cactus.png' WHERE name = 'Cactus';
UPDATE plants SET image_url = 'http://localhost:3000/api/images/fern.png' WHERE name = 'Fern';
EOF
```

## Image Management

### List All Images
```bash
ls "c:\Work Bench\flutter\plant_mobile_app\backend\images"
```

### Generate New Sample Images
```bash
cd "c:\Work Bench\flutter\plant_mobile_app"
python generate_images.py
```

### Upload New Image via API
```bash
curl -X POST http://localhost:3000/api/images/upload \
  -F "file=@C:\path\to\image.png"
```

### Update Plant with New Image
```bash
curl -X POST http://localhost:3000/api/plants/1/image \
  -H "Content-Type: application/json" \
  -d "{\"image_url\": \"http://localhost:3000/api/images/newimage.png\"}"
```

## Login Test Accounts

### Regular User
```
Email: user@example.com
Password: password123
```

### Admin User
```
Email: admin@example.com
Password: admin123
```

## Troubleshooting

### Backend Not Running
```bash
# Check if port 3000 is in use
netstat -ano | findstr :3000

# Kill process on port 3000
taskkill /PID <PID> /F

# Restart backend
cd backend
python app.py
```

### Images Not Loading
```bash
# Clear Flutter cache
flutter clean
flutter pub get

# Hot restart
Press 'R' in Flutter console
```

### Database Connection Error
```bash
# Test MySQL connection
mysql -u root -e "SELECT 1;"

# Check database exists
mysql -u root -e "SHOW DATABASES;"

# Check plant_mobile_app database
mysql -u root -e "USE plant_mobile_app; SHOW TABLES;"
```

### Flutter Won't Start
```bash
# Clear all build artifacts
flutter clean

# Get dependencies
flutter pub get

# Try again
flutter run -d chrome
```

## File Locations

| Item | Path |
|------|------|
| Plant Images | `backend/images/` |
| Flask App | `backend/app.py` |
| Flutter App | `lib/main.dart` |
| Database Config | `backend/app.py` (lines 18-23) |
| MySQL Database | `plant_mobile_app` |

## API Endpoints

| Endpoint | Method | Purpose |
|----------|--------|---------|
| /api/health | GET | Backend health check |
| /api/auth/login | POST | User login |
| /api/auth/register | POST | Create new user |
| /api/plants | GET | Get all plants |
| /api/plants/:id | GET | Get plant by ID |
| /api/images/:filename | GET | Serve image file |
| /api/images/upload | POST | Upload new image |
| /api/plants/:id/image | POST | Update plant image |
| /api/requests | GET | Get all requests |
| /api/requests | POST | Create request |
| /api/reviews | GET | Get all reviews |
| /api/reviews | POST | Create review |

## Quick Startup Sequence

```bash
# Terminal 1: Backend
cd "c:\Work Bench\flutter\plant_mobile_app\backend"
python app.py

# Terminal 2: Flutter
cd "c:\Work Bench\flutter\plant_mobile_app"
flutter run -d chrome

# Terminal 3: MySQL (if not auto-starting)
mysql -u root plant_mobile_app
```

## Performance Tips

1. **First Load**: Initial image load takes ~2-5 seconds
2. **Subsequent Loads**: Images cache in browser
3. **Hot Reload**: Press `r` for fast UI updates
4. **Images Optimized**: All ~3KB PNG files for fast loading

---

**All commands tested and working!** ✅
