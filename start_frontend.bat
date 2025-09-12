@echo off
chcp 65001 >nul
title AHLIS Spell Bee - Frontend Server
color 0A

echo.
echo ========================================
echo    AHLIS SPELL BEE - FRONTEND SERVER
echo ========================================
echo.

:: Set variables
set "SCRIPT_DIR=%~dp0"
set "FRONTEND_DIR=%SCRIPT_DIR%spellbee-frontend"
set "LOG_FILE=%SCRIPT_DIR%frontend_log.txt"

:: Create log file
echo Frontend Log - %date% %time% > "%LOG_FILE%"
echo ======================================== >> "%LOG_FILE%"

:: Function to log messages
:logMessage
echo [%date% %time%] %* >> "%LOG_FILE%"
echo %*
goto :eof

:: Function to check if frontend is already running
:checkFrontendRunning
tasklist /fi "imagename eq node.exe" /fo csv | findstr "npm" >nul
if %errorLevel% equ 0 (
    exit /b 0
) else (
    exit /b 1
)

:: Function to check if port 3000 is in use
:checkPort3000
netstat -ano | findstr ":3000" >nul
if %errorLevel% equ 0 (
    exit /b 0
) else (
    exit /b 1
)

:: Function to start frontend
:startFrontend
call :logMessage "Starting frontend server..."

:: Check if frontend is already running
call :checkFrontendRunning
if %errorLevel% equ 0 (
    call :logMessage "Frontend server is already running!"
    echo Frontend server is already running!
    pause
    exit /b 0
)

:: Check if port 3000 is in use
call :checkPort3000
if %errorLevel% equ 0 (
    call :logMessage "WARNING: Port 3000 is already in use"
    echo WARNING: Port 3000 is already in use
    echo This might conflict with the frontend server
    pause
)

:: Check if frontend directory exists
if not exist "%FRONTEND_DIR%" (
    call :logMessage "ERROR: Frontend directory not found: %FRONTEND_DIR%"
    echo ERROR: Frontend directory not found!
    echo Please ensure the spellbee-frontend folder exists in the same directory as this script.
    pause
    exit /b 1
)

:: Check if Node.js is available
node --version >nul 2>&1
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Node.js not found. Please install Node.js first."
    echo ERROR: Node.js not found!
    echo Please install Node.js from https://nodejs.org
    pause
    exit /b 1
)

:: Check if npm is available
npm --version >nul 2>&1
if %errorLevel% neq 0 (
    call :logMessage "ERROR: npm not found. Please install Node.js first."
    echo ERROR: npm not found!
    echo Please install Node.js from https://nodejs.org
    pause
    exit /b 1
)

:: Check if package.json exists
if not exist "%FRONTEND_DIR%\package.json" (
    call :logMessage "ERROR: package.json not found in frontend directory"
    echo ERROR: package.json not found!
    echo Please ensure this is a valid Node.js project.
    pause
    exit /b 1
)

:: Check if node_modules exists, if not install dependencies
if not exist "%FRONTEND_DIR%\node_modules" (
    call :logMessage "node_modules not found. Installing dependencies..."
    echo Installing frontend dependencies...
    cd /d "%FRONTEND_DIR%"
    npm install
    if %errorLevel% neq 0 (
        call :logMessage "ERROR: Failed to install frontend dependencies"
        echo ERROR: Failed to install frontend dependencies!
        pause
        exit /b 1
    )
    call :logMessage "Frontend dependencies installed successfully"
)

:: Start frontend server
call :logMessage "Starting React development server on http://localhost:3000"
start "Frontend Server" cmd /k "cd /d \"%FRONTEND_DIR%\" && npm start"

:: Wait for server to start
call :logMessage "Waiting for server to start..."
timeout /t 10 /nobreak >nul

:: Check if port 3000 is now in use (server started)
call :checkPort3000
if %errorLevel% equ 0 (
    call :logMessage "Frontend server started successfully!"
    echo Frontend server started successfully!
    echo.
    echo Access points:
    echo Frontend: http://localhost:3000
    echo.
    echo Press any key to open frontend in browser...
    pause >nul
    start http://localhost:3000
) else (
    call :logMessage "ERROR: Failed to start frontend server"
    echo ERROR: Failed to start frontend server!
    echo Check the log file for details.
    pause
    exit /b 1
)

goto :eof

:: Function to stop frontend
:stopFrontend
call :logMessage "Stopping frontend server..."

:: Find and kill frontend processes
taskkill /f /im node.exe /fi "WINDOWTITLE eq Frontend Server*" >nul 2>&1
if %errorLevel% equ 0 (
    call :logMessage "Frontend server stopped successfully"
    echo Frontend server stopped successfully
) else (
    call :logMessage "INFO: No frontend server found running"
    echo No frontend server found running
)

goto :eof

:: Function to show status
:showStatus
call :logMessage "Checking frontend status..."

call :checkFrontendRunning
if %errorLevel% equ 0 (
    call :logMessage "Frontend server is running"
    echo Frontend server is running
    echo Access: http://localhost:3000
) else (
    call :logMessage "Frontend server is not running"
    echo Frontend server is not running
)

call :checkPort3000
if %errorLevel% equ 0 (
    echo Port 3000 is in use (might be by another application)
) else (
    echo Port 3000 is free
)

goto :eof

:: Function to clear cache
:clearCache
call :logMessage "Clearing frontend cache..."

cd /d "%FRONTEND_DIR%"
if exist "node_modules" (
    rmdir /s /q node_modules
    call :logMessage "Cleared node_modules"
)

if exist "package-lock.json" (
    del package-lock.json
    call :logMessage "Deleted package-lock.json"
)

if exist ".next" (
    rmdir /s /q .next
    call :logMessage "Cleared .next build directory"
)

echo Frontend cache cleared
echo Run this script again to reinstall dependencies
goto :eof

:: Main menu
:mainMenu
echo.
echo Frontend Server Management
echo ==========================
echo 1. Start Frontend Server
echo 2. Stop Frontend Server
echo 3. Check Status
echo 4. View Log File
echo 5. Clear Cache
echo 6. Exit
echo.
set /p choice="Enter your choice (1-6): "

if "%choice%"=="1" (
    call :startFrontend
    goto :mainMenu
) else if "%choice%"=="2" (
    call :stopFrontend
    goto :mainMenu
) else if "%choice%"=="3" (
    call :showStatus
    goto :mainMenu
) else if "%choice%"=="4" (
    if exist "%LOG_FILE%" (
        start notepad "%LOG_FILE%"
    ) else (
        echo Log file not found
    )
    goto :mainMenu
) else if "%choice%"=="5" (
    call :clearCache
    goto :mainMenu
) else if "%choice%"=="6" (
    call :logMessage "Script terminated by user"
    echo Goodbye!
    exit /b 0
) else (
    echo Invalid choice. Please try again.
    goto :mainMenu
)

:: Start frontend by default if no arguments provided
if "%~1"=="" (
    call :startFrontend
    pause
)

exit /b 0