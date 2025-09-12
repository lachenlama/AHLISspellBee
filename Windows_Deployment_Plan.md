# Windows Batch Script Deployment Plan for AHLIS Spell Bee

## Overview
This document outlines the plan for creating Windows batch scripts to automate the deployment and startup of the AHLIS Spell Bee application.

## Requirements
- Windows 10/11 operating system
- Administrator privileges for installation
- Internet connection for initial dependency installation

## Script Architecture

### 1. Main Startup Script (`start_spellbee.bat`)
**Purpose**: Complete automated deployment and startup
**Features**:
- Dependency checking and installation (Node.js, Python, PostgreSQL)
- Database setup and initialization
- Frontend and backend startup
- Browser auto-launch
- Error handling and logging

**Flow**:
```
1. Check admin privileges
2. Verify/install dependencies
3. Setup PostgreSQL database
4. Initialize database tables
5. Import word data
6. Start backend server
7. Start frontend server
8. Open browser
```

### 2. Backend Startup Script (`start_backend.bat`)
**Purpose**: Start only the backend server
**Features**:
- FastAPI server startup
- Database connection check
- Error logging
- Auto-restart on crash

### 3. Frontend Startup Script (`start_frontend.bat`)
**Purpose**: Start only the frontend server
**Features**:
- React development server startup
- Port checking
- Error logging

### 4. Database Setup Script (`setup_database.bat`)
**Purpose**: Initialize database and import data
**Features**:
- PostgreSQL service management
- Database and user creation
- Table initialization
- Word data import

### 5. Stop Script (`stop_spellbee.bat`)
**Purpose**: Clean shutdown of all services
**Features**:
- Kill backend processes
- Kill frontend processes
- Stop PostgreSQL service
- Cleanup temporary files

## Implementation Details

### Dependencies Installation
- **Node.js**: Using winget package manager
- **Python**: Using winget package manager
- **PostgreSQL**: Using winget package manager

### Database Configuration
- Local PostgreSQL instance
- Database: `spellbee_db`
- User: `spellbee_user`
- Password: `spellbee_pass`
- Port: `5432`

### Server Configuration
- Backend: `http://localhost:8000`
- Frontend: `http://localhost:3000`
- API Documentation: `http://localhost:8000/docs`

### Error Handling
- Comprehensive logging
- Graceful error messages
- Automatic retry mechanisms
- Fallback options

## Usage Instructions

### First Time Setup
1. Run `start_spellbee.bat` as Administrator
2. Wait for all installations to complete
3. Application will automatically open in browser

### Regular Usage
1. Run `start_spellbee.bat` (no admin required after setup)
2. Application will start existing services

### Manual Control
- Use `start_backend.bat` to start only backend
- Use `start_frontend.bat` to start only frontend
- Use `stop_spellbee.bat` to stop all services

## File Structure
```
AHLISspellBee/
├── start_spellbee.bat          # Main startup script
├── start_backend.bat           # Backend-only startup
├── start_frontend.bat          # Frontend-only startup
├── setup_database.bat          # Database setup
├── stop_spellbee.bat           # Stop all services
├── Backend/                    # Backend source code
├── spellbee-frontend/          # Frontend source code
└── startup_log.txt             # Log file
```

## Security Considerations
- Script requires admin privileges for installation
- Database credentials are stored locally
- Services run on localhost only
- No external dependencies after initial setup

## Troubleshooting
- Check `startup_log.txt` for errors
- Ensure ports 8000 and 3000 are available
- Verify PostgreSQL service is running
- Check firewall settings

## Future Enhancements
- Silent installation options
- Configuration file support
- Multi-language support
- Auto-update functionality