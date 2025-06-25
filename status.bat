@echo off
REM Status monitoring script for Jaguar Metrics system (Windows)

echo 📊 Jaguar Metrics System Status
echo ================================

echo.
echo 🐳 Docker Services Status:
docker-compose ps

echo.
echo 🏥 Application Health Checks:
echo.

echo 🌐 Web Dashboard:
curl -s http://localhost:3000/health | findstr status || echo "❌ Web Dashboard not responding"

echo.
echo 🚨 Emergency App:
curl -s http://localhost:3001/health | findstr status || echo "❌ Emergency App not responding"

echo.
echo 🐰 RabbitMQ Management:
curl -s http://localhost:15672 >nul 2>&1 && echo "✅ RabbitMQ Management accessible" || echo "❌ RabbitMQ Management not accessible"

echo.
echo 🗄️  phpMyAdmin:
curl -s http://localhost:8080 >nul 2>&1 && echo "✅ phpMyAdmin accessible" || echo "❌ phpMyAdmin not accessible"

echo.
echo 📈 Resource Usage:
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}" jaguar_web_dashboard jaguar_urgence_app jaguar_main_app jaguar_mysql jaguar_rabbitmq 2>nul

echo.
echo 📝 Recent Logs (last 10 lines):
echo.
echo --- Web Dashboard ---
docker-compose logs --tail=5 web-dashboard 2>nul

echo.
echo --- Emergency App ---
docker-compose logs --tail=5 urgence-app 2>nul

pause
