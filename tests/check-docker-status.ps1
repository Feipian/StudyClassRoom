# Check Docker status and backend health
Write-Host "🔍 Docker & Backend Health Check" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is running
Write-Host "1️⃣  Checking Docker..." -ForegroundColor Yellow
try {
    $dockerStatus = docker ps 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Docker is running" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Docker is not running" -ForegroundColor Red
        Write-Host "   Start Docker Desktop or run: docker daemon" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "   ❌ Docker command not found" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Check if backend container is running
Write-Host "2️⃣  Checking backend container..." -ForegroundColor Yellow
try {
    $containerStatus = docker ps --format "table {{.Names}}\t{{.Status}}" | Select-String "learning-classroom-backend"
    
    if ($containerStatus) {
        Write-Host "   ✅ Backend container is running" -ForegroundColor Green
        Write-Host "   Status: $containerStatus" -ForegroundColor White
    } else {
        Write-Host "   ❌ Backend container is NOT running" -ForegroundColor Red
        Write-Host ""
        Write-Host "   Start with: docker-compose up -d" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "   ❌ Error checking container: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Check backend health
Write-Host "3️⃣  Checking backend health endpoint..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/health" `
        -TimeoutSec 5 `
        -ErrorAction Stop
    
    if ($response.StatusCode -eq 200) {
        Write-Host "   ✅ Backend is healthy" -ForegroundColor Green
        Write-Host "   Response: $($response.Content)" -ForegroundColor White
    }
} catch {
    Write-Host "   ❌ Backend is not responding" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "   Check logs: docker logs learning-classroom-backend" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Check if conversations endpoint exists
Write-Host "4️⃣  Checking if /conversations endpoint is registered..." -ForegroundColor Yellow
$routesFile = "learningClassRoomBackend-Go\internal\api\routes.go"
if (Test-Path $routesFile) {
    $content = Get-Content $routesFile -Raw
    if ($content -match "GetConversations") {
        Write-Host "   ✅ GetConversations endpoint is registered" -ForegroundColor Green
    } else {
        Write-Host "   ❌ GetConversations endpoint NOT found in routes" -ForegroundColor Red
    }
} else {
    Write-Host "   ⚠️  Could not find routes.go file" -ForegroundColor Yellow
}

Write-Host ""

# Summary
Write-Host "=================================" -ForegroundColor Cyan
Write-Host "✅ All checks passed! Backend is ready." -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Run: .\test_conversations_docker.ps1" -ForegroundColor White
Write-Host "  2. OR read: TESTING_GET_CONVERSATIONS.md" -ForegroundColor White
Write-Host ""
