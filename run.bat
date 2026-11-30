@echo off
title Civitrack Launcher
echo ===================================================
echo           CIVITRACK ONE-CLICK RUNNER
echo ===================================================
echo.

set "ROOT=%~dp0"

:: Check if server is in the current directory or the subfolder
if exist "%ROOT%server\server.js" (
    set "PROJECT_DIR=%ROOT%"
) else if exist "%ROOT%civitrack-civic-issue-reporting-main\server\server.js" (
    set "PROJECT_DIR=%ROOT%civitrack-civic-issue-reporting-main\"
) else (
    echo [ERROR] Could not find the Civitrack server folder!
    echo Looked in:
    echo   %ROOT%server
    echo   %ROOT%civitrack-civic-issue-reporting-main\server
    echo.
    pause
    exit /b 1
)

echo [*] Project detected at: %PROJECT_DIR%

:: Check MongoDB service
echo [*] Checking MongoDB service...
net start MongoDB >nul 2>&1

:: Create server .env if missing
if not exist "%PROJECT_DIR%server\.env" (
    echo [*] Creating server\.env configuration...
    (
        echo PORT=5000
        echo MONGODB_URI=mongodb://127.0.0.1:27017/civic_issue_db
        echo JWT_SECRET=civic_issue_reporting_secret_key_2026
    ) > "%PROJECT_DIR%server\.env"
)

:: Install server dependencies if missing
if not exist "%PROJECT_DIR%server\node_modules" (
    echo [*] Installing server dependencies...
    cd /d "%PROJECT_DIR%server"
    call npm install
)

:: Install client dependencies if missing
if not exist "%PROJECT_DIR%client\node_modules" (
    echo [*] Installing client dependencies...
    cd /d "%PROJECT_DIR%client"
    call npm install
)

:: Start Backend in separate window
echo [*] Starting Backend API Server (port 5000)...
start "Civitrack Backend (Port 5000)" cmd /k "cd /d %PROJECT_DIR%server && node server.js"

:: Wait 2 seconds
timeout /t 2 /nobreak >nul

:: Start Frontend in separate window
echo [*] Starting Frontend App (port 3000)...
start "Civitrack Frontend (Port 3000)" cmd /k "cd /d %PROJECT_DIR%client && npm run dev"

:: Wait 3 seconds and open browser
timeout /t 3 /nobreak >nul
echo [*] Opening Civitrack in your default browser...
start http://localhost:3000

echo.
echo ===================================================
echo  Civitrack is now running!
echo  - Frontend: http://localhost:3000
echo  - Backend:  http://localhost:5000
echo  - Demo login: citizen@civi.track / password123
echo ===================================================
echo.
pause
