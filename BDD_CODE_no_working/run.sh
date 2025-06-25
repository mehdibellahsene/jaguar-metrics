#!/bin/bash

# Jaguar Metrics - Build and Run Script
# This script compiles the Java application and provides options to run different components

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "🔧 Jaguar Metrics - Build and Run System"
echo "========================================"

# Function to build the application
build_app() {
    echo "📦 Building Java application..."
    mvn clean compile package
    
    if [ $? -eq 0 ]; then
        echo "✅ Build successful!"
    else
        echo "❌ Build failed!"
        exit 1
    fi
}

# Function to run a specific producer
run_producer() {
    local producer_class=$1
    local delay=${2:-2}
    
    echo "🚀 Starting $producer_class (sending every ${delay}s)..."
    
    while true; do
        echo "$(date): Sending $producer_class message..."
        java -cp "target/classes:$(mvn dependency:build-classpath -q -Dmdep.outputFile=/dev/stdout)" \
             main.java.$producer_class
        sleep $delay
    done
}

# Function to run the consumer
run_consumer() {
    local consumer_class=$1
    
    echo "🎯 Starting $consumer_class..."
    java -cp "target/classes:$(mvn dependency:build-classpath -q -Dmdep.outputFile=/dev/stdout)" \
         main.java.$consumer_class
}

# Function to start all producers in background
start_all_producers() {
    echo "🚀 Starting all producers..."
    
    run_producer "Prod_SPO2" 3 &
    SPO2_PID=$!
    echo "SPO2 Producer started with PID: $SPO2_PID"
    
    run_producer "Prod_Temp" 4 &
    TEMP_PID=$!
    echo "Temperature Producer started with PID: $TEMP_PID"
    
    run_producer "Prod_VFC" 2 &
    VFC_PID=$!
    echo "Heart Rate Producer started with PID: $VFC_PID"
    
    run_producer "Prod_Vitesse" 5 &
    VITESSE_PID=$!
    echo "Speed Producer started with PID: $VITESSE_PID"
    
    echo "All producers started! Press Ctrl+C to stop all."
    
    # Create a stop script
    cat > stop_producers.sh << EOF
#!/bin/bash
echo "Stopping all producers..."
kill $SPO2_PID $TEMP_PID $VFC_PID $VITESSE_PID 2>/dev/null || true
echo "All producers stopped."
EOF
    chmod +x stop_producers.sh
    
    # Wait for all background jobs
    wait
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [command] [options]"
    echo ""
    echo "Commands:"
    echo "  build                    - Build the Java application"
    echo "  spo2 [delay]            - Run SPO2 producer (default delay: 2s)"
    echo "  temp [delay]            - Run Temperature producer (default delay: 2s)"
    echo "  vfc [delay]             - Run Heart Rate producer (default delay: 2s)"
    echo "  vitesse [delay]         - Run Speed producer (default delay: 2s)"
    echo "  consumer                - Run emergency consumer"
    echo "  main                    - Run main emergency monitoring system"
    echo "  all-producers           - Start all producers in background"
    echo "  docker-up               - Start Docker services"
    echo "  docker-down             - Stop Docker services"
    echo "  logs                    - Show Docker logs"
    echo ""
    echo "Examples:"
    echo "  $0 build"
    echo "  $0 spo2 3                # Send SPO2 readings every 3 seconds"
    echo "  $0 all-producers         # Start all producers"
    echo "  $0 consumer              # Start emergency consumer"
    echo ""
}

# Function to manage Docker
docker_up() {
    echo "🐳 Starting Docker services..."
    docker-compose up -d
    echo "✅ Docker services started!"
    echo "🌐 Web interface: http://localhost:3000"
    echo "🐰 RabbitMQ Management: http://localhost:15672 (guest/guest)"
}

docker_down() {
    echo "🐳 Stopping Docker services..."
    docker-compose down
    echo "✅ Docker services stopped!"
}

show_logs() {
    echo "📋 Docker logs:"
    docker-compose logs -f
}

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    echo "❌ Maven is not installed. Please install Maven first."
    exit 1
fi

# Check if Docker is installed for docker commands
if [[ "$1" == "docker-"* ]] && ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker and Docker Compose first."
    exit 1
fi

# Set environment variables if not set
export BROKER_HOST=${BROKER_HOST:-localhost}
export DB_HOST=${DB_HOST:-localhost}
export DB_PORT=${DB_PORT:-3306}
export DB_NAME=${DB_NAME:-jaguar_metrics}
export DB_USER=${DB_USER:-root}
export DB_PASSWORD=${DB_PASSWORD:-root}

echo "Environment:"
echo "  BROKER_HOST: $BROKER_HOST"
echo "  DB_HOST: $DB_HOST"
echo ""

# Handle commands
case "$1" in
    "build")
        build_app
        ;;
    "spo2")
        build_app
        run_producer "Prod_SPO2" "${2:-2}"
        ;;
    "temp")
        build_app
        run_producer "Prod_Temp" "${2:-2}"
        ;;
    "vfc")
        build_app
        run_producer "Prod_VFC" "${2:-2}"
        ;;
    "vitesse")
        build_app
        run_producer "Prod_Vitesse" "${2:-2}"
        ;;
    "consumer")
        build_app
        run_consumer "Cons_urgence"
        ;;
    "main")
        build_app
        run_consumer "Main_urgence"
        ;;
    "all-producers")
        build_app
        start_all_producers
        ;;
    "docker-up")
        docker_up
        ;;
    "docker-down")
        docker_down
        ;;
    "logs")
        show_logs
        ;;
    "help"|"-h"|"--help")
        show_usage
        ;;
    "")
        show_usage
        ;;
    *)
        echo "❌ Unknown command: $1"
        echo ""
        show_usage
        exit 1
        ;;
esac
