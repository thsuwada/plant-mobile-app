# Plant Mobile App - Database Setup Guide

## Overview
The Flutter application now connects **directly to MySQL** using the `mysql1` package. This eliminates the need for a separate Node.js backend API.

## Prerequisites
- MySQL Server installed and running on `localhost:3306`
- MySQL user: `root` with blank password (default installation)
- `mysql` command available in PATH

## Setup Steps

### Step 1: Create the Database
You have two options:

#### Option A: Automatic Setup (Windows)
Double-click `setup_db.bat` in the project root to automatically create the database and load sample data.

#### Option B: Manual Setup via MySQL CLI
```bash
# Open MySQL command line
mysql -u root

# Then paste the contents of setup_database.sql
mysql -u root < setup_database.sql
```

#### Option C: Manual Setup via MySQL Workbench
1. Open MySQL Workbench
2. Create a new SQL file with the contents of `setup_database.sql`
3. Execute the script (Ctrl+Shift+Enter or Cmd+Shift+Enter)

### Step 2: Verify Database Setup
```bash
mysql -u root plant_mobile_app -e "SELECT * FROM users;"
```

Should show:
```
| id | email               | password  | name       | is_admin |
|----|-------------------|-----------|------------|----------|
| 1  | user@example.com  | password123| John Doe   | 0        |
| 2  | admin@example.com | admin123  | Admin User | 1        |
```

## Database Schema

### Tables Created:
1. **users** - User accounts and authentication
2. **plants** - Plant catalog with locations
3. **plant_requests** - User requests for plant care
4. **reviews** - User reviews and ratings for plants

## Sample Data

### Test Users
| Email | Password | Role |
|-------|----------|------|
| user@example.com | password123 | User |
| admin@example.com | admin123 | Admin |

### Sample Plants (5)
- Rose (37.7749, -122.4194)
- Tulip (37.7749, -122.4294)
- Sunflower (37.7849, -122.4194)
- Cactus (37.7949, -122.4094)
- Fern (37.7649, -122.4294)

## Running the Application

### Step 1: Start MySQL Server
Ensure MySQL is running:
```bash
# Windows (if installed as service)
net start MySQL80  # or your MySQL version

# macOS (Homebrew)
brew services start mysql

# Linux
sudo systemctl start mysql
```

### Step 2: Run Flutter App
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

### Step 3: Login
Use one of the test credentials:
- Email: `user@example.com`
- Password: `password123`

Or for admin:
- Email: `admin@example.com`
- Password: `admin123`

## Connection Configuration

The app connects to MySQL with these settings (in `lib/services/mysql_database.dart`):
- Host: `localhost`
- Port: `3306`
- User: `root`
- Password: (empty)
- Database: `plant_mobile_app`

**To change credentials**, edit `lib/services/mysql_database.dart` in the `getPool()` method:
```dart
static Future<MySQLPool> getPool() async {
  _pool ??= await MySQLPool.create(
    host: 'YOUR_HOST',
    port: 3306,
    user: 'YOUR_USER',
    password: 'YOUR_PASSWORD',
    db: 'plant_mobile_app',
    max: 5,
  );
  return _pool!;
}
```

## Troubleshooting

### Error: "Can't connect to MySQL server"
- Check if MySQL Server is running
- Verify host/port settings
- Verify credentials in `lib/services/mysql_database.dart`

### Error: "Database does not exist"
- Run the setup script: `setup_db.bat`
- Or manually run: `mysql -u root < setup_database.sql`

### Error: "Connection timeout"
- MySQL Server may not be running
- Check Windows Services (Services.msc) for MySQL
- Try restarting MySQL

### "mysql command not found"
- Add MySQL bin folder to PATH
- Windows default: `C:\Program Files\MySQL\MySQL Server 8.0\bin`
- Or use MySQL Workbench instead

## Features Enabled by MySQL Integration

✅ User authentication with persistent sessions  
✅ Plant catalog loaded from database  
✅ User plant requests saved to database  
✅ Plant reviews and ratings persistent  
✅ Multi-user support with proper data isolation  
✅ All data survives app restart  

## Next Steps

1. Run the setup script to create the database
2. Launch the app: `flutter run -d chrome`
3. Login with `user@example.com` / `password123`
4. Explore the map with plant locations
5. Submit plant requests
6. Leave reviews on plants

## Support

If you encounter issues:
1. Check that MySQL is running
2. Verify the connection details in `mysql_database.dart`
3. Check console output for detailed error messages
4. Ensure all sample data was loaded (verify with `setup_database.sql`)
