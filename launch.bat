@echo off
REM Launch script for Jaguar Metrics system (Windows)

echo 🚀 Starting Jaguar Metrics Medical Monitoring System...
echo ==================================================

REM Check if Docker is available
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not installed or not in PATH
    pause
    exit /b 1
)

REM Check if Docker Compose is available
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose is not installed or not in PATH
    pause
    exit /b 1
)

REM Create logs directory if it doesn't exist
if not exist logs mkdir logs

REM Pull latest images
echo 📥 Pulling latest base images...
docker-compose pull mysql rabbitmq phpmyadmin

REM Build and start all services
echo 🔧 Building and starting all services...
docker-compose up --build -d

REM Wait a moment for services to start
echo ⏳ Waiting for services to initialize...
timeout /t 10 /nobreak >nul

REM Show service status
echo 📊 Service Status:
docker-compose ps

echo.
echo 🎉 Jaguar Metrics is now running!
echo ==================================================
echo 🌐 Web Dashboard:       http://localhost:3000
echo 🚨 Emergency App:       http://localhost:3001
echo 🐰 RabbitMQ Management: http://localhost:15672 (guest/guest)
echo 🗄️  phpMyAdmin:         http://localhost:8080
echo ==================================================
echo.
echo 📝 To view logs: docker-compose logs -f [service-name]
echo 🛑 To stop all services: docker-compose down
echo 🔄 To restart: docker-compose restart
echo 🧹 To cleanup: docker-compose down -v --rmi all
echo.
pause
