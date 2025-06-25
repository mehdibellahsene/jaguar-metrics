@echo off
REM Stop script for Jaguar Metrics system (Windows)

echo 🛑 Stopping Jaguar Metrics Medical Monitoring System...
echo ====================================================

REM Stop all services
echo 📤 Stopping all services...
docker-compose down

echo.
echo ✅ All services have been stopped.
echo.
echo 🧹 To remove all data volumes as well, run:
echo    docker-compose down -v
echo.
echo 🗑️  To remove all images as well, run:
echo    docker-compose down -v --rmi all
echo.
pause
