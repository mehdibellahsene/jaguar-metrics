#!/bin/bash
# Stop script for Jaguar Metrics system

echo "🛑 Stopping Jaguar Metrics Medical Monitoring System..."
echo "===================================================="

# Stop all services
echo "📤 Stopping all services..."
docker-compose down

echo ""
echo "✅ All services have been stopped."
echo ""
echo "🧹 To remove all data volumes as well, run:"
echo "   docker-compose down -v"
echo ""
echo "🗑️  To remove all images as well, run:"
echo "   docker-compose down -v --rmi all"
