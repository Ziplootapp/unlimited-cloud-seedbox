# ZipLoot Windows 1-Click Cloud Seedbox Interactive Installer
try {
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[ZipLoot] Cloud Seedbox Installer" -ForegroundColor Green
    Write-Host "==============================================" -ForegroundColor Green

    $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

    # Create project folder locally in the user's CURRENT directory
    $projectFolder = Join-Path $pwd "unlimited-cloud-seedbox-project"
    if (-not (Test-Path $projectFolder)) {
        New-Item -ItemType Directory -Path $projectFolder -ErrorAction SilentlyContinue | Out-Null
    }

    # Generate / Copy template files
    $rawUrl = "https://raw.githubusercontent.com/Ziplootapp/unlimited-cloud-seedbox/main"
    if (Test-Path "$scriptDir\index.js") {
        Copy-Item -Path "$scriptDir\index.js" -Destination "$projectFolder\index.js" -Force
        Copy-Item -Path "$scriptDir\package.json" -Destination "$projectFolder\package.json" -Force
        Copy-Item -Path "$scriptDir\Dockerfile" -Destination "$projectFolder\Dockerfile" -Force
    } else {
        Invoke-WebRequest -Uri "$rawUrl/index.js" -OutFile "$projectFolder\index.js" -UserAgent "Mozilla/5.0"
        Invoke-WebRequest -Uri "$rawUrl/package.json" -OutFile "$projectFolder\package.json" -UserAgent "Mozilla/5.0"
        Invoke-WebRequest -Uri "$rawUrl/Dockerfile" -OutFile "$projectFolder\Dockerfile" -UserAgent "Mozilla/5.0"
    }

    Write-Host "`n[SUCCESS] Project files ready in '$projectFolder'!" -ForegroundColor Green
    Write-Host "--------------------------------------------------------" -ForegroundColor Yellow

    # Question 1: Render Cloud Deployment
    $renderChoice = Read-Host "`nDo you want to deploy to Render Cloud (Free Web URL)? (y/n)"
    if ($renderChoice -eq 'y' -or $renderChoice -eq 'Y') {
        Write-Host "`n[INFO] Opening Render 1-Click Deployment page in your browser..." -ForegroundColor Cyan
        Start-Process "https://render.com/deploy?repo=https://github.com/Ziplootapp/unlimited-cloud-seedbox"
    }

    # Question 2: Local PC Setup
    $localChoice = Read-Host "`nDo you want to run Seedbox locally on this PC? (y/n)"
    if ($localChoice -eq 'y' -or $localChoice -eq 'Y') {
        Write-Host "`n[INFO] Installing dependencies and starting local server..." -ForegroundColor Cyan
        Set-Location $projectFolder
        cmd /c "npm install"
        Write-Host "`n[SUCCESS] Starting Seedbox server on http://localhost:7860..." -ForegroundColor Green
        Start-Process "http://localhost:7860"
        node index.js
    } else {
        Write-Host "`n[COMPLETE] Setup finished! You can start the server anytime with 'node index.js'." -ForegroundColor Green
        Read-Host "Press Enter to exit..."
    }
} catch {
    Write-Host "[ERROR] An unexpected error occurred: $_" -ForegroundColor Red
    Read-Host "Press Enter to exit..."
}
