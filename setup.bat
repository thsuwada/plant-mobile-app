@echo off
REM ============================================================================
REM Plant Mobile App - Complete MySQL + Node.js Setup Script
REM ============================================================================
REM This script will:
REM 1. Create MySQL database
REM 2. Start Node.js backend
REM 3. Show Flutter app connection info
REM ============================================================================

setlocal enabledelayedexpansion
cd /d "%~dp0"

echo.
echo ============================================================================
echo         PLANT MOBILE APP - COMPLETE SETUP SCRIPT
echo ============================================================================
echo.

REM ============================================================================
REM Step 1: Find MySQL Installation
REM ============================================================================
echo [STEP 1] Finding MySQL Installation...
echo.

set MYSQL_PATH=
if exist "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" (
    set "MYSQL_PATH=C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
    echo   ✓ Found MySQL Server 8.0
) else if exist "C:\Program Files\MySQL\MySQL Server 5.7\bin\mysql.exe" (
    set "MYSQL_PATH=C:\Program Files\MySQL\MySQL Server 5.7\bin\mysql.exe"
    echo   ✓ Found MySQL Server 5.7
) else if exist "C:\Program Files (x86)\MySQL\MySQL Server 8.0\bin\mysql.exe" (
    set "MYSQL_PATH=C:\Program Files (x86)\MySQL\MySQL Server 8.0\bin\mysql.exe"
    echo   ✓ Found MySQL Server 8.0 (32-bit)
) else (
    echo   ✗ MySQL not found in standard locations
    echo.
    echo   Please install MySQL or provide the path manually
    pause
    exit /b 1
)

echo   Path: !MYSQL_PATH!
echo.

REM ============================================================================
REM Step 2: Create Database
REM ============================================================================
echo [STEP 2] Creating MySQL Database...
echo.

call "!MYSQL_PATH!" -u root -e "DROP DATABASE IF EXISTS plant_mobile_app;"
call "!MYSQL_PATH!" -u root -e "CREATE DATABASE plant_mobile_app;"

if %errorlevel% neq 0 (
    echo   ✗ Failed to create database
    echo   Make sure MySQL is running and password is blank (for user root)
    pause
    exit /b 1
)

echo   ✓ Database created successfully
echo.

REM ============================================================================
REM Step 3: Create Tables and Insert Sample Data
REM ============================================================================
echo [STEP 3] Creating Database Schema...
echo.

call "!MYSQL_PATH!" -u root plant_mobile_app < setup_database.sql

if %errorlevel% neq 0 (
    echo   ✗ Failed to create tables
    pause
    exit /b 1
)

echo   ✓ Tables and sample data created
echo.

REM ============================================================================
REM Step 4: Verify Database
REM ============================================================================
echo [STEP 4] Verifying Database...
echo.

call "!MYSQL_PATH!" -u root plant_mobile_app -e "SELECT COUNT(*) as 'Total Plants' FROM plants;"
call "!MYSQL_PATH!" -u root plant_mobile_app -e "SELECT COUNT(*) as 'Total Users' FROM users;"

echo   ✓ Database verified
echo.

REM ============================================================================
REM Step 5: Setup Node.js Backend
REM ============================================================================
echo [STEP 5] Setting Up Node.js Backend...
echo.

if not exist "backend\node_modules" (
    echo   Installing npm packages...
    cd backend
    call npm install
    if %errorlevel% neq 0 (
        echo   ✗ npm install failed
        echo   Make sure Node.js is installed from nodejs.org
        pause
        exit /b 1
    )
    cd ..
    echo   ✓ npm packages installed
) else (
    echo   ✓ npm packages already installed
)

echo.

REM ============================================================================
REM Step 6: Display Setup Complete Message
REM ============================================================================
echo.
echo ============================================================================
echo   ✓ SETUP COMPLETE!
echo ============================================================================
echo.
echo   DATABASE:  plant_mobile_app (MySQL)
echo   API PORT:  3000
echo.
echo   SAMPLE CREDENTIALS:
echo   • Email: user@example.com | Password: password123
echo   • Email: admin@example.com | Password: admin123
echo.
echo ============================================================================
echo   NEXT STEPS:
echo ============================================================================
echo.
echo   1. Open a new Command Prompt window
echo   2. Navigate to: cd backend
echo   3. Start the backend: npm start
echo   4. Wait for: "Server running on http://localhost:3000"
echo.
echo   5. Open another Command Prompt window
echo   6. Run Flutter app: flutter run -d chrome
echo   7. Login with credentials above
echo.
echo ============================================================================
echo.

pause
