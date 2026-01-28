# Get Current Working Directory
$CurrentDir = Get-Location

# 1. Environment Check
if (-not (Test-Path "$CurrentDir\artisan")) {
    Write-Host "Error: Please run this script from the Laravel root directory." -ForegroundColor Red
    exit 1
}

# Check for fzf dependency
if (-not (Get-Command "fzf" -ErrorAction SilentlyContinue)) {
    Write-Host "Error: 'fzf' is not installed. Please install it (winget install fzf)." -ForegroundColor Red
    exit 1
}

# 2. Setup Temporary Directory
$TempDir = Join-Path $CurrentDir "temp_migrations_backup"
$MigrationsPath = Join-Path $CurrentDir "database\migrations"
New-Item -ItemType Directory -Force -Path $TempDir | Out-Null

# 3. Select Preview Command
$PreviewCmd = "type"
if (Get-Command "bat" -ErrorAction SilentlyContinue) {
    $PreviewCmd = "bat --color=always"
}

# 4. Interactive Selection via fzf
Write-Host "Fetching migration files..." -ForegroundColor Cyan

# We change location briefly to make fzf display clean filenames
Push-Location $MigrationsPath
$SelectedFiles = Get-ChildItem . -Name | fzf -m `
    --header "SELECT files to KEEP (Press TAB to select, ENTER to confirm)" `
    --preview "$PreviewCmd {}" `
    --preview-window=right:65%:wrap
Pop-Location

if (-not $SelectedFiles) {
    Write-Host "No files selected. Process aborted safely." -ForegroundColor Yellow
    Remove-Item $TempDir -Force -Recurse
    exit 0
}

# 5. Stash Selected Files
Write-Host "Stashing selected files to temporary location..." -ForegroundColor Cyan

foreach ($filename in $SelectedFiles) {
    $sourcePath = Join-Path $MigrationsPath $filename
    if (Test-Path $sourcePath) {
        Move-Item -Path $sourcePath -Destination $TempDir
        Write-Host " [PROTECTED] -> $filename" -ForegroundColor Green
    }
}

# 6. Run Laravel Schema Dump
Write-Host "--------------------------------------------------------"
Write-Host "Running: php artisan schema:dump --prune" -ForegroundColor Cyan
php artisan schema:dump --prune
Write-Host "--------------------------------------------------------"

# 7. Restore Stashed Files
Write-Host "Restoring protected files..." -ForegroundColor Cyan

if (-not (Test-Path $MigrationsPath)) {
    New-Item -ItemType Directory -Path $MigrationsPath | Out-Null
}

$BackedUpFiles = Get-ChildItem $TempDir
if ($BackedUpFiles) {
    foreach ($file in $BackedUpFiles) {
        Move-Item -Path $file.FullName -Destination $MigrationsPath
        Write-Host " [RESTORED] -> $($file.Name)" -ForegroundColor Green
    }
}

# 8. Cleanup
Remove-Item $TempDir -Force -Recurse

Write-Host "--------------------------------------------------------"
Write-Host "Migration squashing completed successfully!" -ForegroundColor Green