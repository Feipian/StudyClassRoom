#!/usr/bin/env pwsh
# Start Go Backend Server for Debugging

Write-Host "🚀 Starting Learning Classroom Backend (Go) for Debugging..." -ForegroundColor Cyan
Write-Host "This is MUCH better than running the .exe!" -ForegroundColor Yellow
Write-Host ""

# Change to backend directory
$backendDir = "C:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
Push-Location $backendDir

Write-Host "📁 Working directory: $(Get-Location)" -ForegroundColor Green
Write-Host ""

# Check if .env exists
if (-not (Test-Path ".env")) {
    Write-Host "❌ ERROR: .env file not found!" -ForegroundColor Red
    Write-Host "   Make sure you're in: $backendDir" -ForegroundColor Yellow
    Pop-Location
    exit 1
}

Write-Host "✅ .env file found" -ForegroundColor Green

# Check if go.mod exists
if (-not (Test-Path "go.mod")) {
    Write-Host "❌ ERROR: go.mod not found!" -ForegroundColor Red
    Write-Host "   Make sure you're in: $backendDir" -ForegroundColor Yellow
    Pop-Location
    exit 1
}

Write-Host "✅ go.mod found" -ForegroundColor Green
Write-Host ""

# Check JWT_SECRET
$jwtSecret = Get-Content .env | Select-String "JWT_SECRET" | Select-Object -First 1
if ($jwtSecret) {
    Write-Host "✅ JWT_SECRET configured" -ForegroundColor Green
} else {
    Write-Host "⚠️  JWT_SECRET not found in .env!" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "🔥 Starting server..." -ForegroundColor Cyan
Write-Host "👉 Press Ctrl+C to stop" -ForegroundColor Yellow
Write-Host ""

# Run the server from the backend directory
& go run .\cmd\server\main.go

Write-Host ""
Write-Host "⏹️  Server stopped" -ForegroundColor Yellow
Pop-Location
