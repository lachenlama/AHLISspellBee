# AHLIS Spell Bee - Windows Deployment

## Overview

This project provides a complete Windows batch script solution for deploying and managing the AHLIS Spell Bee application. The scripts automate the entire process from dependency installation to application startup and cleanup.

## Files

### Batch Scripts
- **[`start_spellbee.bat`](start_spellbee.bat)** - Main startup script (complete deployment)
- **[`start_backend.bat`](start_backend.bat)** - Backend-only startup script
- **[`start_frontend.bat`](start_frontend.bat)** - Frontend-only startup script
- **[`setup_database.bat`](setup_database.bat)** - Database initialization script
- **[`stop_spellbee.bat`](stop_spellbee.bat)** - Stop/cleanup script

### Documentation
- **[`Windows_Deployment_Plan.md`](Windows_Deployment_Plan.md)** - Detailed deployment plan

## Quick Start

### First Time Setup
1. **Run as Administrator**: Right-click on `start_spellbee.bat` and select "Run as administrator"
2. **Wait for Installation**: The script will automatically install:
   - Node.js (for frontend)
   - Python (for backend)
   - PostgreSQL (for database)
3. **Database Setup**: The script will create the database and import word data
4. **Application Start**: Both frontend and backend will start automatically
5. **Browser Opens**: The application will open in your default browser

### Regular Usage
After the initial setup, you can run `start_spellbee.bat` without administrator privileges.

## Script Details

### start_spellbee.bat
**Purpose**: Complete automated deployment and startup
**Features**:
- Installs all required dependencies
- Sets up PostgreSQL database
- Imports word data from CSV files
- Starts both backend and frontend servers
- Opens browser automatically
- Comprehensive error handling and logging

**Usage**:
```batch
# First time (as Administrator)
start_spellbee.bat

# Regular usage
start_spellbee.bat
```

### start_backend.bat
**Purpose**: Start only the FastAPI backend server
**Features**:
- Backend server management (start/stop/status)
- Database connection testing
- Error logging
- Auto-restart capabilities

**Usage**:
```batch
start_backend.bat
```

### start_frontend.bat
**Purpose**: Start only the React frontend server
**Features**:
- Frontend server management (start/stop/status)
- Dependency installation
- Cache management
- Port checking

**Usage**:
```batch
start_frontend.bat
```

### setup_database.bat
**Purpose**: Database initialization and management
**Features**:
- PostgreSQL service management
- Database and user creation
- Table initialization
- Word data import
- Connection testing

**Usage**:
```batch
setup_database.bat
```

### stop_spellbee.bat
**Purpose**: Clean shutdown of all services
**Features**:
- Stops backend server
- Stops frontend server
- Stops PostgreSQL service
- Kills processes by port
- Clears temporary files
- Emergency stop option

**Usage**:
```batch
stop_spellbee.bat
```

## System Requirements

### Operating System
- Windows 10 or Windows 11
- Administrator privileges (for first-time setup)

### Hardware Requirements
- Minimum 4GB RAM
- 2GB free disk space
- Network connection (for initial dependency installation)

### Software Dependencies (auto-installed)
- **Node.js** (LTS version)
- **Python** (3.11 or later)
- **PostgreSQL** (latest version)
- **npm** (comes with Node.js)
- **pip** (comes with Python)

## Configuration

### Database Configuration
- **Database Name**: `spellbee_db`
- **Username**: `spellbee_user`
- **Password**: `spellbee_pass`
- **Host**: `localhost`
- **Port**: `5432`

### Server Configuration
- **Backend URL**: `http://localhost:8000`
- **Frontend URL**: `http://localhost:3000`
- **API Documentation**: `http://localhost:8000/docs`

## Troubleshooting

### Common Issues

#### 1. "Access Denied" Error
**Problem**: Script requires administrator privileges
**Solution**: Right-click the script and select "Run as administrator"

#### 2. "PostgreSQL Service Not Found"
**Problem**: PostgreSQL is not installed or service name is different
**Solution**: 
- Run `setup_database.bat` and select option 2 to start PostgreSQL
- Check Services.msc for PostgreSQL service names

#### 3. "Port Already in Use"
**Problem**: Another application is using port 8000 or 3000
**Solution**:
- Use `stop_spellbee.bat` to kill conflicting processes
- Change ports in the respective configuration files

#### 4. "Dependencies Not Found"
**Problem**: Node.js, Python, or PostgreSQL not installed
**Solution**: Run `start_spellbee.bat` as administrator to install dependencies

#### 5. "Database Connection Failed"
**Problem**: PostgreSQL service not running or database not created
**Solution**: Run `setup_database.bat` to setup database

### Log Files
- **Startup Log**: `startup_log.txt`
- **Backend Log**: `backend_log.txt`
- **Frontend Log**: `frontend_log.txt`
- **Database Log**: `database_log.txt`
- **Stop Log**: `stop_log.txt`

### Manual Checks
1. **Check Services**: Open Task Manager to see if Python and Node.js processes are running
2. **Check Ports**: Open Command Prompt and run `netstat -ano` to check port usage
3. **Check Database**: Use pgAdmin or any PostgreSQL client to connect to `spellbee_db`

## Advanced Usage

### Custom Configuration
To modify database configuration:
1. Edit `Backend/app/database.py`
2. Change the `DATABASE_URL` variable
3. Run `setup_database.bat` to apply changes

### Environment Variables
You can set environment variables to override default configurations:
```batch
set DATABASE_URL=postgresql://user:pass@host:port/db
set NODE_ENV=development
set PYTHONPATH=%PYTHONPATH%;%BACKEND_DIR%
```

### Manual Service Management
```batch
# Start backend only
start_backend.bat

# Start frontend only
start_frontend.bat

# Stop all services
stop_spellbee.bat

# Setup database manually
setup_database.bat
```

## Security Considerations

- **Administrator Privileges**: Required only for initial installation
- **Local Database**: All data stored locally, no external dependencies
- **Firewall**: Windows Firewall may prompt for Node.js and Python access
- **User Permissions**: Database user has limited privileges for security

## Backup and Recovery

### Database Backup
```batch
# Create backup
pg_dump -U spellbee_user -d spellbee_db > backup.sql

# Restore backup
psql -U spellbee_user -d spellbee_db < backup.sql
```

### Application Backup
1. Copy the entire project folder
2. Backup PostgreSQL database separately
3. Keep copies of configuration files

## Performance Optimization

### Database Optimization
- Regular vacuuming: `VACUUM ANALYZE`
- Index optimization: Check query performance
- Connection pooling: Consider for high usage

### Frontend Optimization
- Build for production: `npm run build`
- Enable compression in server configuration
- Use CDN for static assets

### Backend Optimization
- Use production server: Gunicorn instead of Uvicorn
- Enable caching for static files
- Optimize database queries

## Support

### Getting Help
1. Check log files for error messages
2. Review this documentation
3. Run diagnostic scripts
4. Check system requirements

### Contributing
1. Fork the repository
2. Create a feature branch
3. Test your changes
4. Submit a pull request

## License

This project is licensed under the MIT License. See LICENSE file for details.

## Changelog

### Version 1.0.0
- Initial release
- Complete Windows batch script solution
- Automated dependency installation
- Database setup and management
- Error handling and logging
- User-friendly interface

---

**Note**: This deployment solution is designed for Windows environments. For Linux or macOS deployment, refer to the respective documentation.