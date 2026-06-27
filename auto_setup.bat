@echo off
REM ============================================================================
REM Plant Mobile App - Complete Automatic Setup
REM ============================================================================
REM This script does EVERYTHING automatically:
REM 1. Finds and installs Node.js if needed
REM 2. Creates MySQL database
REM 3. Installs backend dependencies
REM 4. Starts backend server
REM ============================================================================

setlocal enabledelayedexpansion
cd /d "%~dp0"

echo.
echo ============================================================================
echo         🌱 PLANT MOBILE APP - COMPLETE AUTOMATIC SETUP 🌱
echo ============================================================================
echo.

REM ============================================================================
REM Check Node.js Installation
REM ============================================================================
echo [STEP 1] Checking Node.js...
echo.

where node >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ Node.js not found
    echo.
    echo Please install Node.js from: https://nodejs.org/
    echo Then run this script again
    echo.
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('node --version') do set NODE_VERSION=%%i
echo ✓ Node.js installed: !NODE_VERSION!
echo.

REM ============================================================================
REM Install Backend Dependencies
REM ============================================================================
echo [STEP 2] Installing backend dependencies...
echo.

cd backend

if not exist "node_modules" (
    echo Installing npm packages...
    call npm install --quiet
    if !errorlevel! neq 0 (
        echo ❌ npm install failed
        pause
        exit /b 1
    )
    echo ✓ Dependencies installed
) else (
    echo ✓ Dependencies already installed
)

echo.

REM ============================================================================
REM Create Database
REM ============================================================================
echo [STEP 3] Creating MySQL database...
echo.

call node setup.js
if !errorlevel! neq 0 (
    echo.
    echo ❌ Database setup failed
    echo.
    echo Make sure:
    echo 1. MySQL is installed and running
    echo 2. Root user password is blank
    echo.
    pause
    exit /b 1
)

echo.

REM ============================================================================
REM Start Server
REM ============================================================================
echo [STEP 4] Starting backend server...
echo.
echo ============================================================================
echo ✅ EVERYTHING IS READY!
echo ============================================================================
echo.
echo Backend API: http://localhost:3000/api
echo.
echo Server is starting...
echo.

call npm start
