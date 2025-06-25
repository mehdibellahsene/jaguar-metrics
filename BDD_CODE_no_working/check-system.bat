@echo off
echo.
echo ============================================================
echo   🔍 JAGUAR METRICS - SYSTEM VERIFICATION
echo ============================================================
echo.

echo Checking system requirements...
echo.

REM Check Docker
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker: NOT INSTALLED
    echo    Please install Docker Desktop from: https://www.docker.com/products/docker-desktop
    set DOCKER_OK=0
) else (
    echo ✅ Docker: INSTALLED
    docker --version
    set DOCKER_OK=1
)

REM Check Docker Compose
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose: NOT AVAILABLE
    set COMPOSE_OK=0
) else (
    echo ✅ Docker Compose: AVAILABLE
    docker-compose --version
    set COMPOSE_OK=1
)

echo.

REM Check if Docker daemon is running
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Daemon: NOT RUNNING
    echo    Please start Docker Desktop
    set DAEMON_OK=0
) else (
    echo ✅ Docker Daemon: RUNNING
    set DAEMON_OK=1
)

echo.

REM Check port availability
echo Checking port availability...

netstat -an | findstr ":3000" >nul 2>&1
if not errorlevel 1 (
    echo ⚠️  Port 3000: IN USE (Web Dashboard port)
) else (
    echo ✅ Port 3000: AVAILABLE (Web Dashboard)
)

netstat -an | findstr ":3306" >nul 2>&1
if not errorlevel 1 (
    echo ⚠️  Port 3306: IN USE (MySQL port)
) else (
    echo ✅ Port 3306: AVAILABLE (MySQL)
)

netstat -an | findstr ":5672" >nul 2>&1
if not errorlevel 1 (
    echo ⚠️  Port 5672: IN USE (RabbitMQ port)
) else (
    echo ✅ Port 5672: AVAILABLE (RabbitMQ)
)

netstat -an | findstr ":15672" >nul 2>&1
if not errorlevel 1 (
    echo ⚠️  Port 15672: IN USE (RabbitMQ Management port)
) else (
    echo ✅ Port 15672: AVAILABLE (RabbitMQ Management)
)

echo.

REM Check disk space
echo Checking disk space...
for /f "tokens=3" %%a in ('dir /-c ^| find "bytes free"') do set free_space=%%a
if %free_space% LSS 2000000000 (
    echo ⚠️  Disk Space: LOW (less than 2GB free)
    echo    Docker images require significant disk space
) else (
    echo ✅ Disk Space: SUFFICIENT
)

echo.

REM Summary
echo ============================================================
echo   📋 SYSTEM READINESS SUMMARY
echo ============================================================

if %DOCKER_OK%==1 if %COMPOSE_OK%==1 if %DAEMON_OK%==1 (
    echo ✅ READY TO DEPLOY
    echo.
    echo All system requirements are met.
    echo You can now run the deployment:
    echo.
    echo   launch.bat          - Full guided deployment
    echo   docker-compose up   - Quick start
    echo.
) else (
    echo ❌ NOT READY
    echo.
    echo Please fix the issues listed above before deploying.
    echo.
    if %DOCKER_OK%==0 (
        echo 1. Install Docker Desktop
    )
    if %DAEMON_OK%==0 (
        echo 2. Start Docker Desktop
    )
    echo.
)

echo Files in current directory:
dir /b *.yml *.bat *.sh *.md 2>nul

echo.
pause
