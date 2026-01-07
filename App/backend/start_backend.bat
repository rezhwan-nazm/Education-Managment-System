@echo off
echo Starting Backend Server...
cd /d "%~dp0"

:: Kill any existing process on port 3000
echo Checking for existing processes on port 3000...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr :3000 ^| findstr LISTENING') do (
    echo Stopping existing process with PID: %%a
    taskkill /F /PID %%a >nul 2>&1
)

IF NOT EXIST "node_modules" (
    echo Installing dependencies...
    call npm install
)

echo Starting server on port 3000...
node server.js
pause
