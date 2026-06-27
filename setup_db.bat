@echo off
echo Setting up Plant Mobile App Database...
echo.
echo Make sure MySQL Server is running on localhost:3306
echo.

REM Run the SQL setup script
mysql -u root < setup_database.sql

if errorlevel 1 (
    echo.
    echo ERROR: Failed to set up database.
    echo Make sure:
    echo   1. MySQL Server is running
    echo   2. 'mysql' command is in your PATH
    echo   3. Your MySQL user is 'root' with blank password
    pause
) else (
    echo.
    echo SUCCESS: Database setup completed!
    echo The 'plant_mobile_app' database has been created with sample data.
    pause
)
