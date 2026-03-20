# Direct SQLite Database Query (No external tools needed!)
# Uses .NET built-in SQLite support

param(
    [string]$Query = "SELECT id, username, email, points, sessions FROM users;",
    [string]$DbPath = "c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db"
)

# Check if database exists
if (-not (Test-Path $DbPath)) {
    Write-Host "Error: Database not found at $DbPath" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "     SQLite Database Query Tool" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

try {
    # Load System.Data.SQLite assembly
    # First try to load from system, if not available, load from local
    $dllPath = ".\System.Data.SQLite.dll"
    
    if (Test-Path $dllPath) {
        [System.Reflection.Assembly]::LoadFrom($dllPath) | Out-Null
    } else {
        # Try using the built-in .NET SQLite support
        Add-Type -AssemblyName System.Data.SQLite -ErrorAction SilentlyContinue
    }
    
    # Create connection
    $connectionString = "Data Source=$DbPath;Version=3;"
    $connection = New-Object System.Data.SQLite.SQLiteConnection
    $connection.ConnectionString = $connectionString
    $connection.Open()
    
    Write-Host "Query: $Query" -ForegroundColor Yellow
    Write-Host ""
    
    # Execute query
    $command = $connection.CreateCommand()
    $command.CommandText = $Query
    
    $adapter = New-Object System.Data.SQLite.SQLiteDataAdapter
    $adapter.SelectCommand = $command
    
    $dataTable = New-Object System.Data.DataTable
    $adapter.Fill($dataTable) | Out-Null
    
    $connection.Close()
    
    # Display results
    if ($dataTable.Rows.Count -eq 0) {
        Write-Host "No results found." -ForegroundColor Yellow
    } else {
        $dataTable | Format-Table -AutoSize
        Write-Host ""
        Write-Host "Total rows: $($dataTable.Rows.Count)" -ForegroundColor Green
    }
    
} catch {
    Write-Host ""
    Write-Host "Error: System.Data.SQLite not available" -ForegroundColor Red
    Write-Host ""
    Write-Host "Solution: Use the REST API instead!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Option 1: Use check-database.ps1" -ForegroundColor Cyan
    Write-Host "  .\check-database.ps1" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Option 2: Use REST API directly" -ForegroundColor Cyan
    Write-Host "  Invoke-WebRequest -Uri 'http://localhost:8080/api/leaderboard' -Method Get | ConvertFrom-Json" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Option 3: Install SQLite3" -ForegroundColor Cyan
    Write-Host "  Download from: https://www.sqlite.org/download.html" -ForegroundColor Gray
    Write-Host ""
}
