@echo off
chcp 65001 >nul
title AHLIS Spell Bee - Startup Script
color 0A

echo.
echo ========================================
echo    AHLIS SPELL BEE - STARTUP SCRIPT
echo ========================================
echo.

:: Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Please run this script as Administrator!
    echo Right-click on the script and select "Run as administrator"
    pause
    exit /b 1
)

:: Set variables
set "SCRIPT_DIR=%~dp0"
set "BACKEND_DIR=%SCRIPT_DIR%Backend"
set "FRONTEND_DIR=%SCRIPT_DIR%spellbee-frontend"
set "LOG_FILE=%SCRIPT_DIR%startup_log.txt"

:: Create log file
echo Startup Log - %date% %time% > "%LOG_FILE%"
echo ======================================== >> "%LOG_FILE%"

:: Function to log messages
:logMessage
echo [%date% %time%] %* >> "%LOG_FILE%"
echo %*
goto :eof

:: Function to check if command exists
:commandExists
where %1 >nul 2>&1
if %errorLevel% equ 0 (
    exit /b 0
) else (
    exit /b 1
)

:: Function to install Node.js
:installNodejs
call :logMessage "Installing Node.js..."
winget install --id OpenJS.NodeJS.LTS -e
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Failed to install Node.js"
    pause
    exit /b 1
)
call :logMessage "Node.js installed successfully"
goto :eof

:: Function to install Python
:installPython
call :logMessage "Installing Python..."
winget install --id Python.Python.3.11 -e
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Failed to install Python"
    pause
    exit /b 1
)
call :logMessage "Python installed successfully"
goto :eof

:: Function to install PostgreSQL
:installPostgreSQL
call :logMessage "Installing PostgreSQL..."
winget install --id EnterpriseDB.PostgreSQL -e
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Failed to install PostgreSQL"
    pause
    exit /b 1
)
call :logMessage "PostgreSQL installed successfully"
goto :eof

:: Function to check and install dependencies
:checkDependencies
call :logMessage "Checking dependencies..."

:: Check Node.js
call :commandExists node
if %errorLevel% neq 0 (
    call :installNodejs
)

:: Check Python
call :commandExists python
if %errorLevel% neq 0 (
    call :installPython
)

:: Check PostgreSQL
call :commandExists psql
if %errorLevel% neq 0 (
    call :installPostgreSQL
)

:: Check pip
call :commandExists pip
if %errorLevel% neq 0 (
    call :logMessage "Installing pip..."
    python -m ensurepip --upgrade
)

call :logMessage "All dependencies checked/installed"
goto :eof

:: Function to setup database
:setupDatabase
call :logMessage "Setting up database..."

:: Check if PostgreSQL is running
net start | findstr "postgresql-x64" >nul
if %errorLevel% neq 0 (
    call :logMessage "Starting PostgreSQL service..."
    net start postgresql-x64
    if %errorLevel% neq 0 (
        call :logMessage "ERROR: Failed to start PostgreSQL service"
        pause
        exit /b 1
    )
)

:: Create database and user
call :logMessage "Creating database and user..."
psql -U postgres -c "CREATE DATABASE spellbee_db;" 2>nul
psql -U postgres -c "CREATE USER spellbee_user WITH PASSWORD 'spellbee_pass';" 2>nul
psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE spellbee_db TO spellbee_user;" 2>nul
psql -U postgres -c "\c spellbee_db; GRANT ALL ON SCHEMA public TO spellbee_user;" 2>nul

:: Update database configuration
call :logMessage "Updating database configuration..."
if exist "%BACKEND_DIR%\app\database.py" (
    (echo from sqlalchemy import create_engine
    echo from sqlalchemy.ext.declarative import declarative_base
    echo from sqlalchemy.orm import sessionmaker, Session
    echo import os
    echo.
    echo DATABASE_URL = os.getenv('DATABASE_URL', 'postgresql://spellbee_user:spellbee_pass@localhost:5432/spellbee_db')
    echo engine = create_engine(DATABASE_URL)
    echo SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    echo Base = declarative_base()
    echo.
    echo def check_db_connection():
    echo     try:
    echo         with engine.connect() as connection:
    echo             print("Database connected successfully.")
    echo     except Exception as e:
    echo         print(f"Error connecting to the database: {e}")
    echo.
    echo def get_db():
    echo     db = SessionLocal()
    echo     try:
    echo         yield db
    echo     finally:
    echo         db.close()) > "%BACKEND_DIR%\app\database_new.py"
    
    move /y "%BACKEND_DIR%\app\database_new.py" "%BACKEND_DIR%\app\database.py" >nul
)

:: Install Python dependencies
call :logMessage "Installing Python dependencies..."
cd /d "%BACKEND_DIR%"
pip install -r requirements.txt
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Failed to install Python dependencies"
    pause
    exit /b 1
)

:: Initialize database
call :logMessage "Initializing database..."
python initalise_db.py
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Failed to initialize database"
    pause
    exit /b 1
)

:: Import words
call :logMessage "Importing words data..."
python import_words.py
if %errorLevel% neq 0 (
    call :logMessage "WARNING: Failed to import words data, continuing..."
)

call :logMessage "Database setup completed"
goto :eof

:: Function to setup frontend
:setupFrontend
call :logMessage "Setting up frontend..."

:: Install Node.js dependencies
cd /d "%FRONTEND_DIR%"
call :logMessage "Installing frontend dependencies..."
npm install
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Failed to install frontend dependencies"
    pause
    exit /b 1
)

call :logMessage "Frontend setup completed"
goto :eof

:: Function to start backend
:startBackend
call :logMessage "Starting backend server..."
start "Backend Server" cmd /k "cd /d \"%BACKEND_DIR%\" && python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000"
timeout /t 5 /nobreak >nul
goto :eof

:: Function to start frontend
:startFrontend
call :logMessage "Starting frontend server..."
start "Frontend Server" cmd /k "cd /d \"%FRONTEND_DIR%\" && npm start"
timeout /t 10 /nobreak >nul
goto :eof

:: Function to open browser
:openBrowser
call :logMessage "Opening browser..."
start http://localhost:3000
goto :eof

:: Main execution
call :logMessage "Starting AHLIS Spell Bee application..."

:: Check and install dependencies
call :checkDependencies

:: Setup database
call :setupDatabase

:: Setup frontend
call :setupFrontend

:: Start backend
call :startBackend

:: Start frontend
call :startFrontend

:: Open browser
call :openBrowser

call :logMessage "Application started successfully!"
echo.
echo ========================================
echo    APPLICATION STARTED SUCCESSFULLY!
echo ========================================
echo.
echo Backend: http://localhost:8000
echo Frontend: http://localhost:3000
echo API Docs: http://localhost:8000/docs
echo.
echo Close this window to keep the application running.
echo Press any key to open the application in browser...
pause >nul

start http://localhost:3000

echo.
echo Application is running in separate windows.
echo Close all windows to stop the application.
echo.
pause