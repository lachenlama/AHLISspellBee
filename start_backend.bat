@echo off
chcp 65001 >nul
title AHLIS Spell Bee - Backend Server
color 0A

echo.
echo ========================================
echo    AHLIS SPELL BEE - BACKEND SERVER
echo ========================================
echo.

:: Set variables
set "SCRIPT_DIR=%~dp0"
set "BACKEND_DIR=%SCRIPT_DIR%Backend"
set "LOG_FILE=%SCRIPT_DIR%backend_log.txt"

:: Create log file
echo Backend Log - %date% %time% > "%LOG_FILE%"
echo ======================================== >> "%LOG_FILE%"

:: Function to log messages
:logMessage
echo [%date% %time%] %* >> "%LOG_FILE%"
echo %*
goto :eof

:: Function to check if backend is already running
:checkBackendRunning
tasklist /fi "imagename eq python.exe" /fo csv | findstr "uvicorn" >nul
if %errorLevel% equ 0 (
    exit /b 0
) else (
    exit /b 1
)

:: Function to start backend
:startBackend
call :logMessage "Starting backend server..."

:: Check if backend is already running
call :checkBackendRunning
if %errorLevel% equ 0 (
    call :logMessage "Backend server is already running!"
    echo Backend server is already running!
    pause
    exit /b 0
)

:: Check if backend directory exists
if not exist "%BACKEND_DIR%" (
    call :logMessage "ERROR: Backend directory not found: %BACKEND_DIR%"
    echo ERROR: Backend directory not found!
    echo Please ensure the Backend folder exists in the same directory as this script.
    pause
    exit /b 1
)

:: Check if Python is available
python --version >nul 2>&1
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Python not found. Please install Python first."
    echo ERROR: Python not found!
    echo Please install Python from https://python.org
    pause
    exit /b 1
)

:: Check if required files exist
if not exist "%BACKEND_DIR%\app\main.py" (
    call :logMessage "ERROR: Backend main.py not found"
    echo ERROR: Backend main.py not found!
    pause
    exit /b 1
)

:: Start backend server
call :logMessage "Starting FastAPI server on http://localhost:8000"
start "Backend Server" cmd /k "cd /d \"%BACKEND_DIR%\" && python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000"

:: Wait for server to start
call :logMessage "Waiting for server to start..."
timeout /t 3 /nobreak >nul

:: Check if server is running
call :checkBackendRunning
if %errorLevel% equ 0 (
    call :logMessage "Backend server started successfully!"
    echo Backend server started successfully!
    echo.
    echo Access points:
    echo API: http://localhost:8000
    echo Docs: http://localhost:8000/docs
    echo.
    echo Press any key to open API documentation...
    pause >nul
    start http://localhost:8000/docs
) else (
    call :logMessage "ERROR: Failed to start backend server"
    echo ERROR: Failed to start backend server!
    echo Check the log file for details.
    pause
    exit /b 1
)

goto :eof

:: Function to stop backend
:stopBackend
call :logMessage "Stopping backend server..."

:: Find and kill backend processes
taskkill /f /im python.exe /fi "WINDOWTITLE eq Backend Server*" >nul 2>&1
if %errorLevel% equ 0 (
    call :logMessage "Backend server stopped successfully"
    echo Backend server stopped successfully
) else (
    call :logMessage "INFO: No backend server found running"
    echo No backend server found running
)

goto :eof

:: Function to show status
:showStatus
call :logMessage "Checking backend status..."

call :checkBackendRunning
if %errorLevel% equ 0 (
    call :logMessage "Backend server is running"
    echo Backend server is running
    echo Access: http://localhost:8000
) else (
    call :logMessage "Backend server is not running"
    echo Backend server is not running
)

goto :eof

:: Main menu
:mainMenu
echo.
echo Backend Server Management
echo ==========================
echo 1. Start Backend Server
echo 2. Stop Backend Server
echo 3. Check Status
echo 4. View Log File
echo 5. Exit
echo.
set /p choice="Enter your choice (1-5): "

if "%choice%"=="1" (
    call :startBackend
    goto :mainMenu
) else if "%choice%"=="2" (
    call :stopBackend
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
    call :logMessage "Script terminated by user"
    echo Goodbye!
    exit /b 0
) else (
    echo Invalid choice. Please try again.
    goto :mainMenu
)

:: Start backend by default if no arguments provided
if "%~1"=="" (
    call :startBackend
    pause
)

exit /b 0