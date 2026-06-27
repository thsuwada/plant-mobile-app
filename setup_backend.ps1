# Plant Mobile App - Backend Setup Script

Write-Host "================================"
Write-Host "Plant Mobile App - Backend Setup"
Write-Host "================================"
Write-Host ""

# Check if Node.js is installed
$nodeCheck = & {
    try {
        $version = node --version
        return $true
    } catch {
        return $false
    }
}

if (-not $nodeCheck) {
    Write-Host "Node.js is not installed."
    Write-Host "Please install Node.js from https://nodejs.org/"
    Write-Host ""
    Write-Host "Or use one of these commands:"
    Write-Host "  - choco install nodejs (if Chocolatey is installed)"
    Write-Host "  - winget install OpenJS.NodeJS"
    Write-Host ""
    exit 1
}

Write-Host "✓ Node.js is installed"
Write-Host ""

# Navigate to backend directory
Set-Location "backend"

# Install dependencies
Write-Host "Installing dependencies..."
npm install

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to install dependencies"
    exit 1
}

Write-Host "✓ Dependencies installed"
Write-Host ""

# Start the server
Write-Host "Starting backend server..."
Write-Host "Server will be running on http://localhost:3000"
Write-Host ""
npm start
