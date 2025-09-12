# Unified Startup Script Plan for AHLIS Spell Bee

## Overview
This document outlines the plan to create a single shell script that can start both the backend and frontend of the AHLIS Spell Bee application with minimal user interaction.

## Current State Analysis

### Existing Scripts
- `start_spellbee.bat` - Complete setup script (requires admin, installs dependencies)
- `start_backend.bat` - Backend-only startup script
- `start_frontend.bat` - Frontend-only startup script
- `stop_spellbee.bat` - Stop all services script

### Current Architecture
- **Backend**: FastAPI server on `http://localhost:8000`
- **Frontend**: React development server on `http://localhost:3000`
- **Database**: PostgreSQL on `localhost:5432`
- **Dependencies**: Python, Node.js, PostgreSQL

## Requirements for Unified Script

### Primary Goals
1. **Single Command**: Start both backend and frontend with one script
2. **No Admin Required**: Should work without administrator privileges after initial setup
3. **Smart Detection**: Check if services are already running
4. **Error Handling**: Comprehensive error checking and logging
5. **User Friendly**: Clear status messages and automatic browser opening

### Technical Requirements
- Check if backend (Python/uvicorn) is already running
- Check if frontend (Node.js/npm) is already running
- Verify all dependencies are installed
- Install missing frontend dependencies if needed
- Start backend server first (since frontend depends on it)
- Start frontend server
- Open browser automatically
- Provide status feedback

## Script Design

### File Structure
```
AHLISspellBee/
├── start_all.bat              # NEW: Unified startup script
├── start_spellbee.bat         # Existing: Full setup script
├── start_backend.bat          # Existing: Backend-only
├── start_frontend.bat         # Existing: Frontend-only
├── stop_spellbee.bat          # Existing: Stop all services
├── all_services_log.txt       # NEW: Log file for unified script
└── [other existing files]
```

### Script Flow
```mermaid
graph TD
    A[Start Script] --> B[Check if services already running]
    B --> C{Both running?}
    C -->|Yes| D[Show status, open browser]
    C -->|No| E[Start backend server]
    E --> F{Backend started?}
    F -->|No| G[Show error, exit]
    F -->|Yes| H[Start frontend server]
    H --> I{Frontend started?}
    I -->|No| J[Show error, exit]
    I -->|Yes| K[Open browser, show success]
```

### Key Functions
1. **logMessage()** - Centralized logging to file and console
2. **checkBackendRunning()** - Check if backend process is active
3. **checkFrontendRunning()** - Check if frontend port is in use
4. **startBackend()** - Start FastAPI server with error handling
5. **startFrontend()** - Start React server with dependency check
6. **openBrowser()** - Open frontend in default browser
7. **showStatus()** - Display current service status

## Implementation Details

### Backend Startup
- Command: `python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000`
- Directory: `Backend/`
- Dependencies: Python, requirements.txt
- Checks: Python availability, main.py existence

### Frontend Startup
- Command: `npm start`
- Directory: `spellbee-frontend/`
- Dependencies: Node.js, npm, package.json
- Auto-install: node_modules if missing
- Port: 3000

### Error Handling
- Missing dependencies: Clear error messages with installation links
- Port conflicts: Warning messages
- File not found: Specific error messages
- Process failures: Log details and user-friendly messages

### Logging
- File: `all_services_log.txt`
- Format: `[timestamp] message`
- Includes: Startup sequence, errors, status checks

## Usage Instructions

### First Time Setup
1. Run `start_spellbee.bat` as Administrator (one-time setup)
2. This installs Python, Node.js, PostgreSQL, and sets up database
3. Verify all services work individually

### Regular Usage
1. Simply run `start_all.bat`
2. Script will:
   - Check if services are already running
   - Start backend if needed
   - Start frontend if needed
   - Open browser automatically
   - Show status messages

### Manual Control Options
- Use existing `start_backend.bat` for backend-only
- Use existing `start_frontend.bat` for frontend-only
- Use existing `stop_spellbee.bat` to stop all services

## Benefits of Unified Script

### For Users
- **Simplicity**: One command to start everything
- **Convenience**: No need to remember multiple scripts
- **Automation**: Browser opens automatically
- **Status**: Clear feedback on what's happening

### For Developers
- **Maintainability**: Single point of control for startup
- **Consistency**: Unified error handling and logging
- **Testing**: Easy to test both services together
- **Deployment**: Simplified deployment process

## Security Considerations

### Current Security
- Services run on localhost only
- No external dependencies after setup
- Database credentials are local
- Script doesn't require admin privileges after setup

### Safety Features
- Process checks before starting
- Graceful error handling
- No force killing of processes
- Clear user feedback

## Troubleshooting Guide

### Common Issues
1. **Port already in use**
   - Solution: Check what's using the port, or use `stop_spellbee.bat`
   
2. **Missing dependencies**
   - Solution: Run `start_spellbee.bat` as Administrator

3. **Database connection errors**
   - Solution: Ensure PostgreSQL is running via `setup_database.bat`

4. **Frontend build errors**
   - Solution: Clear cache with `start_frontend.bat` option 5

### Log Files
- `all_services_log.txt` - Unified script logs
- `backend_log.txt` - Backend-specific logs
- `frontend_log.txt` - Frontend-specific logs
- `startup_log.txt` - Full setup logs

## Future Enhancements

### Phase 1 (Current)
- Create unified startup script
- Add comprehensive error handling
- Implement smart service detection

### Phase 2 (Optional)
- Add configuration file support
- Implement silent mode option
- Add service restart on crash
- Create Windows service wrapper

### Phase 3 (Advanced)
- Add multi-language support
- Implement auto-update functionality
- Add monitoring and health checks
- Create deployment package

## Conclusion

The unified startup script will provide a simple, user-friendly way to start both backend and frontend services with a single command. It builds upon the existing robust infrastructure while adding convenience and automation for regular users.

The script will be designed to work seamlessly with the existing setup while providing a better user experience for daily development and testing.