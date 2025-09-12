@echo off
chcp 65001 >nul
title AHLIS Spell Bee - Stop Services
color 0C

echo.
echo ========================================
echo    AHLIS SPELL BEE - STOP SERVICES
echo ========================================
echo.

:: Set variables
set "SCRIPT_DIR=%~dp0"
set "LOG_FILE=%SCRIPT_DIR%stop_log.txt"

:: Create log file
echo Stop Log - %date% %time% > "%LOG_FILE%"
echo ======================================== >> "%LOG_FILE%"

:: Function to log messages
:logMessage
echo [%date% %time%] %* >> "%LOG_FILE%"
echo %*
goto :eof

:: Function to stop backend services
:stopBackend
call :logMessage "Stopping backend services..."

:: Kill Python processes running uvicorn
taskkill /f /im python.exe /fi "WINDOWTITLE eq Backend Server*" >nul 2>&1
if %errorLevel% equ 0 (
    call :logMessage "Backend server processes terminated"
    echo Backend server stopped
) else (
    call :logMessage "No backend server processes found"
    echo No backend server running
)

:: Kill any remaining Python processes on port 8000
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8000"') do (
    taskkill /f /pid %%a >nul 2>&1
    call :logMessage "Killed process %%a on port 8000"
)

goto :eof

:: Function to stop frontend services
:stopFrontend
call :logMessage "Stopping frontend services..."

:: Kill Node.js processes running npm
taskkill /f /im node.exe /fi "WINDOWTITLE eq Frontend Server*" >nul 2>&1
if %errorLevel% equ 0 (
    call :logMessage "Frontend server processes terminated"
    echo Frontend server stopped
) else (
    call :logMessage "No frontend server processes found"
    echo No frontend server running
)

:: Kill any remaining Node.js processes on port 3000
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3000"') do (
    taskkill /f /pid %%a >nul 2>&1
    call :logMessage "Killed process %%a on port 3000"
)

goto :eof

:: Function to stop PostgreSQL service
:stopPostgreSQL
call :logMessage "Stopping PostgreSQL service..."

:: Stop PostgreSQL service
net stop postgresql-x64 >nul 2>&1
if %errorLevel% equ 0 (
    call :logMessage "PostgreSQL service stopped successfully"
    echo PostgreSQL service stopped
) else (
    :: Try alternative service names
    net stop postgresql >nul 2>&1
    if %errorLevel% equ 0 (
        call :logMessage "PostgreSQL service stopped successfully"
        echo PostgreSQL service stopped
    ) else (
        call :logMessage "PostgreSQL service not found or already stopped"
        echo PostgreSQL service not running
    )
)

goto :eof

:: Function to kill processes by port
:killByPort
set "port=%~1"
call :logMessage "Killing processes on port %port%..."

for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%port%"') do (
    taskkill /f /pid %%a >nul 2>&1
    call :logMessage "Killed process %%a on port %port%"
)

goto :eof

:: Function to clear temporary files
:clearTempFiles
call :logMessage "Clearing temporary files..."

:: Clear npm cache
npm cache clean --force >nul 2>&1
if %errorLevel% equ 0 (
    call :logMessage "NPM cache cleared"
) else (
    call :logMessage "Failed to clear NPM cache"
)

:: Clear Python cache
if exist "Backend\__pycache__" (
    rmdir /s /q "Backend\__pycache__" >nul 2>&1
    call :logMessage "Python __pycache__ cleared"
)

:: Clear React build cache
if exist "spellbee-frontend\.next" (
    rmdir /s /q "spellbee-frontend\.next" >nul 2>&1
    call :logMessage "React build cache cleared"
)

:: Clear log files older than 7 days
forfiles /p "%SCRIPT_DIR%" /m *log.txt /d -7 /c "cmd /c del @path" >nul 2>&1
call :logMessage "Old log files cleaned"

echo Temporary files cleared
goto :eof

:: Function to show running processes
:showProcesses
call :logMessage "Showing running processes..."

echo.
echo Currently running processes:
echo ============================

:: Check backend processes
tasklist /fi "imagename eq python.exe" /fo csv | findstr "uvicorn" >nul
if %errorLevel% equ 0 (
    echo Backend: RUNNING
    tasklist /fi "imagename eq python.exe" /fo list | findstr "uvicorn"
) else (
    echo Backend: NOT RUNNING
)

:: Check frontend processes
tasklist /fi "imagename eq node.exe" /fo csv | findstr "npm" >nul
if %errorLevel% equ 0 (
    echo Frontend: RUNNING
    tasklist /fi "imagename eq node.exe" /fo list | findstr "npm"
) else (
    echo Frontend: NOT RUNNING
)

:: Check PostgreSQL service
net start | findstr "postgresql" >nul
if %errorLevel% equ 0 (
    echo PostgreSQL: RUNNING
) else (
    echo PostgreSQL: NOT RUNNING
)

:: Check port usage
echo.
echo Port usage:
echo ===========
netstat -ano | findstr ":8000" >nul
if %errorLevel% equ 0 (
    echo Port 8000: IN USE (Backend)
) else (
    echo Port 8000: FREE
)

netstat -ano | findstr ":3000" >nul
if %errorLevel% equ 0 (
    echo Port 3000: IN USE (Frontend)
) else (
    echo Port 3000: FREE
)

goto :eof

:: Function to emergency stop
:emergencyStop
call :logMessage "EMERGENCY STOP - Killing all related processes..."

:: Kill all Python processes
taskkill /f /im python.exe >nul 2>&1
call :logMessage "All Python processes terminated"

:: Kill all Node.js processes
taskkill /f /im node.exe >nul 2>&1
call :logMessage "All Node.js processes terminated"

:: Kill all npm processes
taskkill /f /im npm.exe >nul 2>&1
call :logMessage "All npm processes terminated"

:: Kill processes on common ports
call :killByPort 8000
call :killByPort 3000
call :killByPort 5432

call :logMessage "Emergency stop completed"
echo EMERGENCY STOP COMPLETED!
echo All related processes have been terminated.
goto :eof

:: Function to confirm action
:confirmAction
set "confirm=%~1"
set "message=%~2"

echo %message%
echo Are you sure? (Y/N)
set /p confirm="> "

if /i "%confirm%"=="Y" (
    exit /b 0
) else if /i "%confirm%"=="YES" (
    exit /b 0
) else (
    exit /b 1
)

goto :eof

:: Main menu
:mainMenu
echo.
echo Stop Services Menu
echo ==================
echo 1. Stop Backend Server
echo 2. Stop Frontend Server
echo 3. Stop PostgreSQL Service
echo 4. Stop All Services
echo 5. Kill Processes by Port
echo 6. Show Running Processes
echo 7. Clear Temporary Files
echo 8. Emergency Stop (Force Kill All)
echo 9. View Log File
echo 10. Exit
echo.
set /p choice="Enter your choice (1-10): "

if "%choice%"=="1" (
    call :stopBackend
    pause
    goto :mainMenu
) else if "%choice%"=="2" (
    call :stopFrontend
    pause
    goto :mainMenu
) else if "%choice%"=="3" (
    call :stopPostgreSQL
    pause
    goto :mainMenu
) else if "%choice%"=="4" (
    call :confirmAction "confirm" "This will stop all services. Continue? (Y/N)"
    if %errorLevel% equ 0 (
        call :stopBackend
        call :stopFrontend
        call :stopPostgreSQL
        echo.
        echo All services stopped successfully!
    )
    pause
    goto :mainMenu
) else if "%choice%"=="5" (
    echo Enter port number to kill processes:
    set /p port="> "
    if not "%port%"=="" (
        call :killByPort "%port%"
        echo Processes on port %port% killed
    )
    pause
    goto :mainMenu
) else if "%choice%"=="6" (
    call :showProcesses
    pause
    goto :mainMenu
) else if "%choice%"=="7" (
    call :confirmAction "confirm" "This will clear temporary files. Continue? (Y/N)"
    if %errorLevel% equ 0 (
        call :clearTempFiles
    )
    pause
    goto :mainMenu
) else if "%choice%"=="8" (
    call :confirmAction "confirm" "EMERGENCY STOP will kill ALL processes. Continue? (Y/N)"
    if %errorLevel% equ 0 (
        call :emergencyStop
    )
    pause
    goto :mainMenu
) else if "%choice%"=="9" (
    if exist "%LOG_FILE%" (
        start notepad "%LOG_FILE%"
    ) else (
        echo Log file not found
    )
    goto :mainMenu
) else if "%choice%"=="10" (
    call :logMessage "Stop services script terminated by user"
    echo Goodbye!
    exit /b 0
) else (
    echo Invalid choice. Please try again.
    goto :mainMenu
)

:: Stop all services by default if no arguments provided
if "%~1"=="" (
    echo.
    echo Stopping all AHLIS Spell Bee services...
    echo ========================================
    call :stopBackend
    call :stopFrontend
    call :stopPostgreSQL
    echo.
    echo All services stopped successfully!
    echo.
    pause
)

exit /b 0