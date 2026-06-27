#!/usr/bin/env python3
"""
Plant Mobile App - Automatic Setup Script
Sets up MySQL database and starts backend server
"""

import subprocess
import sys
import os
import time
import mysql.connector
from pathlib import Path

def print_header(text):
    print("\n" + "="*80)
    print(f"  {text}")
    print("="*80 + "\n")

def print_step(step_num, text):
    print(f"\n[STEP {step_num}] {text}")
    print("-" * 80 + "\n")

def run_command(cmd, description=""):
    """Run a shell command and return success status"""
    try:
        if description:
            print(f"  Running: {description}")
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
        return result.returncode == 0, result.stdout, result.stderr
    except Exception as e:
        return False, "", str(e)

def check_node_js():
    """Check if Node.js is installed"""
    print_step(1, "Checking Node.js Installation")
    
    success, stdout, stderr = run_command("node --version", "Getting Node.js version")
    if success:
        version = stdout.strip()
        print(f"  ✓ Node.js installed: {version}\n")
        return True
    else:
        print(f"  ❌ Node.js not found")
        print(f"  Please install from: https://nodejs.org/\n")
        return False

def check_mysql():
    """Check if MySQL is running"""
    print_step(2, "Checking MySQL Connection")
    
    try:
        conn = mysql.connector.connect(
            host="localhost",
            user="root",
            password="",
            port=3306
        )
        print(f"  ✓ Connected to MySQL\n")
        conn.close()
        return True
    except Exception as e:
        print(f"  ❌ Cannot connect to MySQL: {e}")
        print(f"  Make sure MySQL service is running\n")
        return False

def create_database():
    """Create database and tables"""
    print_step(3, "Creating Database and Tables")
    
    try:
        conn = mysql.connector.connect(
            host="localhost",
            user="root",
            password="",
            port=3306
        )
        cursor = conn.cursor()
        
        # Read setup SQL
        setup_file = Path(__file__).parent / "backend" / "setup.sql"
        if not setup_file.exists():
            print(f"  ❌ setup.sql not found at {setup_file}")
            return False
        
        with open(setup_file, 'r') as f:
            sql_commands = f.read()
        
        # Execute SQL
        for command in sql_commands.split(';'):
            if command.strip():
                try:
                    cursor.execute(command)
                except Exception as e:
                    if 'already exists' not in str(e):
                        print(f"  ⚠️  {e}")
        
        conn.commit()
        cursor.close()
        
        # Verify
        cursor = conn.cursor()
        cursor.execute("SELECT COUNT(*) FROM plant_mobile_app.plants")
        plant_count = cursor.fetchone()[0]
        cursor.execute("SELECT COUNT(*) FROM plant_mobile_app.users")
        user_count = cursor.fetchone()[0]
        
        print(f"  ✓ Database created successfully")
        print(f"  ✓ Tables: plants ({plant_count}), users ({user_count})\n")
        
        cursor.close()
        conn.close()
        return True
        
    except Exception as e:
        print(f"  ❌ Error creating database: {e}\n")
        return False

def install_dependencies():
    """Install npm dependencies"""
    print_step(4, "Installing Backend Dependencies")
    
    backend_path = Path(__file__).parent / "backend"
    node_modules = backend_path / "node_modules"
    
    if node_modules.exists():
        print(f"  ✓ Dependencies already installed\n")
        return True
    
    print(f"  Installing npm packages...")
    success, stdout, stderr = run_command(
        f"cd {backend_path} && npm install",
        "Installing packages"
    )
    
    if success:
        print(f"  ✓ Dependencies installed\n")
        return True
    else:
        print(f"  ❌ npm install failed:")
        print(f"  {stderr}\n")
        return False

def start_backend():
    """Start backend server"""
    print_step(5, "Starting Backend Server")
    
    backend_path = Path(__file__).parent / "backend"
    
    print(f"  Starting server on http://localhost:3000\n")
    
    # Change to backend directory and start
    os.chdir(backend_path)
    result = subprocess.run("npm start", shell=True)
    
    return result.returncode == 0

def main():
    """Main setup flow"""
    print_header("🌱 PLANT MOBILE APP - COMPLETE AUTOMATIC SETUP 🌱")
    
    # Check Node.js
    if not check_node_js():
        sys.exit(1)
    
    # Check MySQL
    if not check_mysql():
        sys.exit(1)
    
    # Create database
    if not create_database():
        sys.exit(1)
    
    # Install dependencies
    if not install_dependencies():
        sys.exit(1)
    
    # Start backend
    print_header("✅ SETUP COMPLETE - STARTING BACKEND")
    print("\n📋 Test Credentials:")
    print("  Email: user@example.com")
    print("  Password: password123\n")
    print("⚠️  KEEP THIS WINDOW OPEN - Backend must stay running\n")
    
    start_backend()

if __name__ == "__main__":
    main()
