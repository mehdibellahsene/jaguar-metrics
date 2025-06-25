#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print colored output
print_color() {
    printf "${1}${2}${NC}\n"
}

# Function to print section headers
print_header() {
    echo ""
    print_color $CYAN "============================================================"
    print_color $CYAN "  🏥 JAGUAR METRICS - DOCKER DEPLOYMENT LAUNCHER"
    print_color $CYAN "============================================================"
    echo ""
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to wait for user input
wait_for_user() {
    read -p "Press Enter to continue..."
}

# Function to ask yes/no question
ask_yes_no() {
    while true; do
        read -p "$1 (y/n): " yn
        case $yn in
            [Yy]* ) return 0;;
            [Nn]* ) return 1;;
            * ) echo "Please answer yes or no.";;
        esac
    done
}

print_header

# Check if Docker is available
if ! command_exists docker; then
    print_color $RED "❌ Docker is not installed!"
    echo "Please install Docker first:"
    echo "  - Ubuntu/Debian: sudo apt-get install docker.io"
    echo "  - CentOS/RHEL: sudo yum install docker"
    echo "  - macOS: Download Docker Desktop from docker.com"
    exit 1
fi

if ! command_exists docker-compose; then
    print_color $RED "❌ Docker Compose is not installed!"
    echo "Please install Docker Compose first:"
    echo "  - pip install docker-compose"
    echo "  - Or download from: https://docs.docker.com/compose/install/"
    exit 1
fi

# Check if Docker daemon is running
if ! docker info >/dev/null 2>&1; then
    print_color $RED "❌ Docker daemon is not running!"
    echo "Please start Docker first:"
    echo "  - Linux: sudo systemctl start docker"
    echo "  - macOS: Start Docker Desktop"
    exit 1
fi

print_color $GREEN "✅ Docker is available"
echo ""

# Check for existing containers
print_color $BLUE "🔍 Checking for existing Jaguar Metrics containers..."
if docker ps -q --filter "name=jaguar_" | grep -q .; then
    echo ""
    print_color $YELLOW "⚠️  Some Jaguar Metrics containers are already running."
    echo ""
    if ask_yes_no "Do you want to stop them and restart?"; then
        echo ""
        print_color $YELLOW "🛑 Stopping existing containers..."
        docker-compose down
        print_color $GREEN "✅ Containers stopped"
        echo ""
    fi
fi

print_color $BLUE "🚀 Starting Jaguar Metrics Medical Monitoring System..."
echo ""
echo "This will start the following services:"
print_color $CYAN "  📊 MySQL Database (Port 3306)"
print_color $CYAN "  🐰 RabbitMQ Message Broker (Port 5672, Management: 15672)"
print_color $CYAN "  ☕ Java Main Consumer Application"
print_color $CYAN "  📡 SPO2 Producer (every 3 seconds)"
print_color $CYAN "  🌡️  Temperature Producer (every 4 seconds)"
print_color $CYAN "  💓 Heart Rate Producer (every 2 seconds)"
print_color $CYAN "  🏃 Speed Producer (every 5 seconds)"
print_color $CYAN "  🌐 Web Dashboard (Port 3000)"
echo ""

if ! ask_yes_no "Continue with deployment?"; then
    echo "Deployment cancelled."
    exit 0
fi

echo ""
print_color $BLUE "🔨 Building and starting all services..."
echo "This may take a few minutes on first run..."
echo ""

# Start services in detached mode
if ! docker-compose up -d --build; then
    echo ""
    print_color $RED "❌ Failed to start services!"
    echo "Check the error messages above."
    echo ""
    echo "Common solutions:"
    echo "- Make sure ports 3000, 3306, 5672, 15672 are not in use"
    echo "- Check Docker daemon is running"
    echo "- Try: docker-compose down then run this script again"
    echo ""
    exit 1
fi

echo ""
print_color $YELLOW "⏳ Waiting for services to initialize..."

# Wait for services to be healthy
timeout=120
elapsed=0

while [ $elapsed -lt $timeout ]; do
    # Check if MySQL is ready
    if docker exec jaguar_mysql mysqladmin ping -h localhost -u root -proot >/dev/null 2>&1; then
        mysql_ready=true
    else
        mysql_ready=false
    fi
    
    # Check if RabbitMQ is ready
    if docker exec jaguar_broker rabbitmq-diagnostics ping >/dev/null 2>&1; then
        rabbitmq_ready=true
    else
        rabbitmq_ready=false
    fi
    
    if [ "$mysql_ready" = true ] && [ "$rabbitmq_ready" = true ]; then
        break
    fi
    
    printf "   ⏰ Waiting for database and message broker... (%ds)\n" $elapsed
    sleep 5
    elapsed=$((elapsed + 5))
done

if [ $elapsed -ge $timeout ]; then
    echo ""
    print_color $YELLOW "⚠️  Services are taking longer than expected to start."
    echo "Continuing anyway..."
fi

echo ""
print_color $GREEN "✅ All services are running!"
echo ""

# Show service status
print_color $BLUE "📋 Service Status:"
docker-compose ps

echo ""
print_color $GREEN "🌐 ACCESS POINTS:"
print_color $CYAN "════════════════════════════════════════════════════"
print_color $YELLOW "  🏥 Medical Dashboard:     http://localhost:3000"
print_color $YELLOW "  🐰 RabbitMQ Management:   http://localhost:15672"
print_color $CYAN "      Username: guest / Password: guest"
print_color $YELLOW "  📊 MySQL Database:        localhost:3306"
print_color $CYAN "      Username: root / Password: root"
print_color $CYAN "      Database: jaguar_metrics"
echo ""

print_color $GREEN "📊 MONITORING:"
print_color $CYAN "════════════════════════════════════════════════════"
print_color $CYAN "  Real-time vital signs will appear on the dashboard"
print_color $CYAN "  System generates:"
print_color $CYAN "    • 70% normal readings"
print_color $CYAN "    • 30% abnormal readings (for alert testing)"
echo ""

print_color $GREEN "🚨 ALERT THRESHOLDS:"
print_color $CYAN "════════════════════════════════════════════════════"
print_color $CYAN "  • SPO2: Alert if < 90% or > 100%"
print_color $CYAN "  • Temperature: Alert if < 36°C or > 38°C"
print_color $CYAN "  • Heart Rate: Alert if < 60 or > 100 bpm"
print_color $CYAN "  • Speed: Alert if > 120 km/h"
echo ""

print_color $GREEN "🔧 MANAGEMENT COMMANDS:"
print_color $CYAN "════════════════════════════════════════════════════"
print_color $CYAN "  View logs:        docker-compose logs -f"
print_color $CYAN "  Stop system:      docker-compose down"
print_color $CYAN "  Restart service:  docker-compose restart [service_name]"
print_color $CYAN "  Check status:     docker-compose ps"
echo ""

if ask_yes_no "Open the web dashboard in your browser?"; then
    print_color $BLUE "🌐 Opening dashboard..."
    if command_exists xdg-open; then
        xdg-open http://localhost:3000
    elif command_exists open; then
        open http://localhost:3000
    else
        echo "Please open http://localhost:3000 in your browser"
    fi
fi

echo ""
print_color $GREEN "✅ DEPLOYMENT COMPLETE!"
echo ""
echo "The Jaguar Metrics Medical Monitoring System is now running."
echo "Press Enter to view real-time logs, or Ctrl+C to exit."
echo ""
wait_for_user

echo ""
print_color $BLUE "📝 Showing real-time logs (Press Ctrl+C to exit)..."
echo ""
docker-compose logs -f
