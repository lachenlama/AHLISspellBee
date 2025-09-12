@echo off
chcp 65001 >nul
title AHLIS Spell Bee - Database Setup
color 0A

echo.
echo ========================================
echo    AHLIS SPELL BEE - DATABASE SETUP
echo ========================================
echo.

:: Set variables
set "SCRIPT_DIR=%~dp0"
set "BACKEND_DIR=%SCRIPT_DIR%Backend"
set "LOG_FILE=%SCRIPT_DIR%database_log.txt"

:: Create log file
echo Database Log - %date% %time% > "%LOG_FILE%"
echo ======================================== >> "%LOG_FILE%"

:: Function to log messages
:logMessage
echo [%date% %time%] %* >> "%LOG_FILE%"
echo %*
goto :eof

:: Function to check if PostgreSQL is installed
:checkPostgreSQL
call :logMessage "Checking PostgreSQL installation..."

psql --version >nul 2>&1
if %errorLevel% equ 0 (
    call :logMessage "PostgreSQL is installed"
    exit /b 0
) else (
    call :logMessage "PostgreSQL is not installed"
    exit /b 1
)

:: Function to start PostgreSQL service
:startPostgreSQL
call :logMessage "Starting PostgreSQL service..."

net start postgresql-x64 >nul 2>&1
if %errorLevel% equ 0 (
    call :logMessage "PostgreSQL service started successfully"
    exit /b 0
) else (
    :: Try alternative service names
    net start postgresql >nul 2>&1
    if %errorLevel% equ 0 (
        call :logMessage "PostgreSQL service started successfully"
        exit /b 0
    ) else (
        call :logMessage "ERROR: Failed to start PostgreSQL service"
        echo Please start PostgreSQL manually using Services.msc
        exit /b 1
    )
)

:: Function to create database and user
:createDatabase
call :logMessage "Creating database and user..."

:: Create database
psql -U postgres -c "CREATE DATABASE spellbee_db;" 2>nul
if %errorLevel% equ 0 (
    call :logMessage "Database 'spellbee_db' created successfully"
) else (
    call :logMessage "Database 'spellbee_db' already exists or creation failed"
)

:: Create user
psql -U postgres -c "CREATE USER spellbee_user WITH PASSWORD 'spellbee_pass';" 2>nul
if %errorLevel% equ 0 (
    call :logMessage "User 'spellbee_user' created successfully"
) else (
    call :logMessage "User 'spellbee_user' already exists or creation failed"
)

:: Grant privileges
psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE spellbee_db TO spellbee_user;" 2>nul
psql -U postgres -c "\c spellbee_db; GRANT ALL ON SCHEMA public TO spellbee_user;" 2>nul

call :logMessage "Database privileges granted"
exit /b 0

:: Function to update database configuration
:updateConfig
call :logMessage "Updating database configuration..."

if exist "%BACKEND_DIR%\app\database.py" (
    :: Create backup of original file
    copy "%BACKEND_DIR%\app\database.py" "%BACKEND_DIR%\app\database.py.backup" >nul
    
    :: Update database URL to use local PostgreSQL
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
    call :logMessage "Database configuration updated"
) else (
    call :logMessage "ERROR: database.py not found"
    echo ERROR: database.py not found in Backend/app/
    pause
    exit /b 1
)

exit /b 0

:: Function to install Python dependencies
:installDependencies
call :logMessage "Installing Python dependencies..."

cd /d "%BACKEND_DIR%"
pip install -r requirements.txt
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Failed to install Python dependencies"
    echo ERROR: Failed to install Python dependencies!
    pause
    exit /b 1
)

call :logMessage "Python dependencies installed successfully"
exit /b 0

:: Function to initialize database tables
:initializeTables
call :logMessage "Initializing database tables..."

cd /d "%BACKEND_DIR%"
python initalise_db.py
if %errorLevel% neq 0 (
    call :logMessage "ERROR: Failed to initialize database tables"
    echo ERROR: Failed to initialize database tables!
    pause
    exit /b 1
)

call :logMessage "Database tables initialized successfully"
exit /b 0

:: Function to import words data
:importWords
call :logMessage "Importing words data..."

cd /d "%BACKEND_DIR%"
python import_words.py
if %errorLevel% neq 0 (
    call :logMessage "WARNING: Failed to import words data"
    echo WARNING: Failed to import words data!
    echo This might be due to missing CSV files or database connection issues.
    echo.
    echo Press any key to continue anyway...
    pause >nul
) else (
    call :logMessage "Words data imported successfully"
)

exit /b 0

:: Function to test database connection
:testConnection
call :logMessage "Testing database connection..."

cd /d "%BACKEND_DIR%"
python -c "from app.database import check_db_connection; check_db_connection()" 2>nul
if %errorLevel% equ 0 (
    call :logMessage "Database connection test successful"
    echo Database connection test successful!
) else (
    call :logMessage "ERROR: Database connection test failed"
    echo ERROR: Database connection test failed!
    echo Check PostgreSQL service and configuration.
    pause
    exit /b 1
)

exit /b 0

:: Function to show database status
:showStatus
call :logMessage "Checking database status..."

:: Check PostgreSQL service
net start | findstr "postgresql" >nul
if %errorLevel% equ 0 (
    echo PostgreSQL service: RUNNING
) else (
    echo PostgreSQL service: STOPPED
)

:: Check database connection
call :testConnection

:: Check tables
echo.
echo Checking database tables...
psql -U spellbee_user -d spellbee_db -c "\dt" 2>nul
if %errorLevel% equ 0 (
    echo Database tables: Accessible
) else (
    echo Database tables: Not accessible
)

:: Check word counts
echo.
echo Word counts by difficulty:
for /L %%i in (1,1,5) do (
    psql -U spellbee_user -d spellbee_db -c "SELECT COUNT(*) FROM words_sheet%%i WHERE used = false;" 2>nul | findstr "[0-9]" >nul
    if %errorLevel% equ 0 (
        psql -U spellbee_user -d spellbee_db -c "SELECT COUNT(*) FROM words_sheet%%i WHERE used = false;" 2>nul | findstr "[0-9]"
    ) else (
        echo Sheet %%i: No data or table not found
    )
)

goto :eof

:: Main menu
:mainMenu
echo.
echo Database Setup Menu
echo ===================
echo 1. Complete Database Setup
echo 2. Start PostgreSQL Service
echo 3. Create Database and User
echo 4. Update Configuration
echo 5. Install Dependencies
echo 6. Initialize Tables
echo 7. Import Words Data
echo 8. Test Connection
echo 9. Show Database Status
echo 10. View Log File
echo 11. Exit
echo.
set /p choice="Enter your choice (1-11): "

if "%choice%"=="1" (
    call :checkPostgreSQL
    if %errorLevel% neq 0 (
        echo PostgreSQL is not installed. Please install it first.
        pause
        goto :mainMenu
    )
    
    call :startPostgreSQL
    if %errorLevel% neq 0 (
        pause
        goto :mainMenu
    )
    
    call :createDatabase
    call :updateConfig
    call :installDependencies
    call :initializeTables
    call :importWords
    call :testConnection
    
    echo.
    echo ========================================
    echo    DATABASE SETUP COMPLETED!
    echo ========================================
    echo.
    pause
    goto :mainMenu
) else if "%choice%"=="2" (
    call :startPostgreSQL
    pause
    goto :mainMenu
) else if "%choice%"=="3" (
    call :createDatabase
    pause
    goto :mainMenu
) else if "%choice%"=="4" (
    call :updateConfig
    pause
    goto :mainMenu
) else if "%choice%"=="5" (
    call :installDependencies
    pause
    goto :mainMenu
) else if "%choice%"=="6" (
    call :initializeTables
    pause
    goto :mainMenu
) else if "%choice%"=="7" (
    call :importWords
    pause
    goto :mainMenu
) else if "%choice%"=="8" (
    call :testConnection
    pause
    goto :mainMenu
) else if "%choice%"=="9" (
    call :showStatus
    pause
    goto :mainMenu
) else if "%choice%"=="10" (
    if exist "%LOG_FILE%" (
        start notepad "%LOG_FILE%"
    ) else (
        echo Log file not found
    )
    goto :mainMenu
) else if "%choice%"=="11" (
    call :logMessage "Database setup script terminated by user"
    echo Goodbye!
    exit /b 0
) else (
    echo Invalid choice. Please try again.
    goto :mainMenu
)

:: Run complete setup by default if no arguments provided
if "%~1"=="" (
    call :checkPostgreSQL
    if %errorLevel% neq 0 (
        echo PostgreSQL is not installed. Please install it first.
        pause
        exit /b 1
    )
    
    call :startPostgreSQL
    if %errorLevel% neq 0 (
        pause
        exit /b 1
    )
    
    call :createDatabase
    call :updateConfig
    call :installDependencies
    call :initializeTables
    call :importWords
    call :testConnection
    
    echo.
    echo ========================================
    echo    DATABASE SETUP COMPLETED!
    echo ========================================
    echo.
    pause
)

exit /b 0