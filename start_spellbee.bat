@echo off
title SpellBee Development Servers
setlocal EnableDelayedExpansion

:: Set the base directory
set "BASE_DIR=%~dp0"
set "BACKEND_DIR=%BASE_DIR%Backend"
set "FRONTEND_DIR=%BASE_DIR%spellbee-frontend"

echo ### SpellBee Development Environment Setup ###

:: Check and setup virtual environment in root directory
cd /d "%BASE_DIR%"

:: Check if virtual environment exists
if not exist ".venv" (
    echo Creating virtual environment in root directory...
    python -m venv .venv
    if errorlevel 1 (
        echo Error: Failed to create virtual environment
        pause
        exit /b 1
    )
    
    :: First time setup - activate and install requirements
    call .venv\Scripts\activate
    echo Installing Python dependencies...
    pip install -r requirements.txt
    if errorlevel 1 (
        echo Error: Failed to install requirements
        pause
        exit /b 1
    )
) else (
    echo Virtual environment found, activating...
    call .venv\Scripts\activate
)

:: Start the backend server in a new window
start "SpellBee Backend" cmd /k "cd /d "%BACKEND_DIR%" && call "%BASE_DIR%.venv\Scripts\activate" && uvicorn app.main:app --reload"

:: Wait for backend to initialize
echo Waiting for backend to initialize...
timeout /t 5 /nobreak >nul

:: Check and setup Frontend
cd /d "%FRONTEND_DIR%"

:: Check if node_modules exists
if not exist "node_modules" (
    echo Installing frontend dependencies...
    call npm install
    if errorlevel 1 (
        echo Error: Failed to install frontend dependencies
        pause
        exit /b 1
    )
)

:: Start the frontend server
start "SpellBee Frontend" cmd /k "cd /d "%FRONTEND_DIR%" && npm start"

echo.
echo Backend server running at http://localhost:8000
echo Frontend server running at http://localhost:3000
echo.
echo Close this window to keep the servers running...
pause