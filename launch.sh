#!/bin/bash
# Launch script for Jaguar Metrics system

echo "🚀 Starting Jaguar Metrics Medical Monitoring System..."
echo "=================================================="

# Check if Docker and Docker Compose are available
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed or not in PATH"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed or not in PATH"
    exit 1
fi

# Create logs directory if it doesn't exist
mkdir -p logs

# Pull latest images
echo "📥 Pulling latest base images..."
docker-compose pull mysql rabbitmq phpmyadmin

# Build and start all services
echo "🔧 Building and starting all services..."
docker-compose up --build -d

# Wait a moment for services to start
echo "⏳ Waiting for services to initialize..."
sleep 10

# Show service status
echo "📊 Service Status:"
docker-compose ps

echo ""
echo "🎉 Jaguar Metrics is now running!"
echo "=================================================="
echo "🌐 Web Dashboard:     http://localhost:3000"
echo "🚨 Emergency App:     http://localhost:3001"
echo "🐰 RabbitMQ Management: http://localhost:15672 (guest/guest)"
echo "🗄️  phpMyAdmin:       http://localhost:8080"
echo "=================================================="
echo ""
echo "📝 To view logs: docker-compose logs -f [service-name]"
echo "🛑 To stop all services: docker-compose down"
echo "🔄 To restart: docker-compose restart"
echo "🧹 To cleanup: docker-compose down -v --rmi all"
