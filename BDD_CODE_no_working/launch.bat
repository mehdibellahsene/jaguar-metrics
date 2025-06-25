@echo off
setlocal enabledelayedexpansion

echo.
echo ============================================================
echo   🏥 JAGUAR METRICS - DOCKER DEPLOYMENT LAUNCHER
echo ============================================================
echo.

REM Check if Docker is available
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not installed or not running!
    echo Please install Docker Desktop and make sure it's running.
    echo Download from: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)

docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose is not available!
    echo Please install Docker Compose.
    pause
    exit /b 1
)

echo ✅ Docker is available
echo.

REM Check if any containers are already running
echo 🔍 Checking for existing Jaguar Metrics containers...
docker ps -q --filter "name=jaguar_" >nul 2>&1
if not errorlevel 1 (
    echo.
    echo ⚠️  Some Jaguar Metrics containers are already running.
    echo.
    choice /C YN /M "Do you want to stop them and restart"
    if errorlevel 2 goto :skip_cleanup
    if errorlevel 1 (
        echo.
        echo 🛑 Stopping existing containers...
        docker-compose down
        echo ✅ Containers stopped
        echo.
    )
)

:skip_cleanup

echo 🚀 Starting Jaguar Metrics Medical Monitoring System...
echo.
echo This will start the following services:
echo   📊 MySQL Database (Port 3306)
echo   🐰 RabbitMQ Message Broker (Port 5672, Management: 15672)
echo   ☕ Java Main Consumer Application
echo   📡 SPO2 Producer (every 3 seconds)
echo   🌡️  Temperature Producer (every 4 seconds) 
echo   💓 Heart Rate Producer (every 2 seconds)
echo   🏃 Speed Producer (every 5 seconds)
echo   🌐 Web Dashboard (Port 3000)
echo.

choice /C YN /M "Continue with deployment"
if errorlevel 2 (
    echo Deployment cancelled.
    pause
    exit /b 0
)

echo.
echo 🔨 Building and starting all services...
echo This may take a few minutes on first run...
echo.

REM Start services in detached mode
docker-compose up -d --build

if errorlevel 1 (
    echo.
    echo ❌ Failed to start services!
    echo Check the error messages above.
    echo.
    echo Common solutions:
    echo - Make sure ports 3000, 3306, 5672, 15672 are not in use
    echo - Check Docker Desktop is running
    echo - Try: docker-compose down then run this script again
    echo.
    pause
    exit /b 1
)

echo.
echo ⏳ Waiting for services to initialize...

REM Wait for services to be healthy
set /a timeout=120
set /a elapsed=0

:wait_loop
if %elapsed% GEQ %timeout% (
    echo.
    echo ⚠️  Services are taking longer than expected to start.
    echo Continuing anyway...
    goto :services_ready
)

REM Check if MySQL is ready
docker exec jaguar_mysql mysqladmin ping -h localhost -u root -proot >nul 2>&1
set mysql_ready=!errorlevel!

REM Check if RabbitMQ is ready
docker exec jaguar_broker rabbitmq-diagnostics ping >nul 2>&1
set rabbitmq_ready=!errorlevel!

if !mysql_ready! EQU 0 if !rabbitmq_ready! EQU 0 (
    goto :services_ready
)

echo   ⏰ Waiting for database and message broker... (%elapsed%s)
timeout /t 5 /nobreak >nul
set /a elapsed+=5
goto :wait_loop

:services_ready
echo.
echo ✅ All services are running!
echo.

REM Show service status
echo 📋 Service Status:
docker-compose ps

echo.
echo 🌐 ACCESS POINTS:
echo ════════════════════════════════════════════════════
echo   🏥 Medical Dashboard:     http://localhost:3000
echo   🐰 RabbitMQ Management:   http://localhost:15672
echo       Username: guest / Password: guest
echo   📊 MySQL Database:        localhost:3306
echo       Username: root / Password: root
echo       Database: jaguar_metrics
echo.

echo 📊 MONITORING:
echo ════════════════════════════════════════════════════
echo   Real-time vital signs will appear on the dashboard
echo   System generates:
echo     • 70%% normal readings
echo     • 30%% abnormal readings (for alert testing)
echo.

echo 🚨 ALERT THRESHOLDS:
echo ════════════════════════════════════════════════════
echo   • SPO2: Alert if ^< 90%% or ^> 100%%
echo   • Temperature: Alert if ^< 36°C or ^> 38°C
echo   • Heart Rate: Alert if ^< 60 or ^> 100 bpm
echo   • Speed: Alert if ^> 120 km/h
echo.

echo 🔧 MANAGEMENT COMMANDS:
echo ════════════════════════════════════════════════════
echo   View logs:        docker-compose logs -f
echo   Stop system:      docker-compose down
echo   Restart service:  docker-compose restart [service_name]
echo   Check status:     docker-compose ps
echo.

choice /C YN /M "Open the web dashboard in your browser"
if errorlevel 1 (
    echo 🌐 Opening dashboard...
    start http://localhost:3000
)

echo.
echo ✅ DEPLOYMENT COMPLETE!
echo.
echo The Jaguar Metrics Medical Monitoring System is now running.
echo Press any key to view real-time logs, or close this window.
echo.
pause

echo.
echo 📝 Showing real-time logs (Press Ctrl+C to exit)...
echo.
docker-compose logs -f
