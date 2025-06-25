#!/bin/bash

# Demo script for Jaguar Metrics
# This script demonstrates the medical monitoring system

echo "🏥 Jaguar Metrics - Medical Monitoring System Demo"
echo "================================================="
echo ""
echo "This demo will show you the complete medical monitoring system."
echo ""

# Function to print section headers
print_section() {
    echo ""
    echo "🔹 $1"
    echo "$(printf '─%.0s' {1..50})"
}

# Function to pause and wait for user input
pause() {
    echo ""
    read -p "Press Enter to continue..."
    echo ""
}

print_section "System Overview"
cat << EOF
The Jaguar Metrics system monitors vital signs in real-time:

📊 COMPONENTS:
- Producers: Generate simulated medical device data
  • SPO2 (Blood Oxygen): 70-100% (Alert: <90%)
  • Temperature: 34-40°C (Alert: <36°C or >38°C)
  • Heart Rate: 40-140 bpm (Alert: <60 or >100 bpm)
  • Speed/Movement: 0-120 km/h (Alert: >120 km/h)

- Consumers: Process data and detect emergencies
- Database: Store historical data and alerts
- Web Dashboard: Real-time visualization

🔧 TECHNOLOGIES:
- Java 17 with Maven
- RabbitMQ for messaging
- MySQL for data storage
- Node.js web dashboard
- Docker for deployment
EOF

pause

print_section "Quick Start Options"
cat << EOF
Choose your preferred method to run the system:

OPTION 1: Docker (Recommended)
  ./run.sh docker-up
  - Starts all services automatically
  - Access web dashboard: http://localhost:3000
  - RabbitMQ Management: http://localhost:15672

OPTION 2: Local Development
  1. Start RabbitMQ and MySQL services
  2. ./run.sh build
  3. ./run.sh main (start consumer)
  4. ./run.sh spo2 3 (start SPO2 producer)
  5. ./run.sh temp 4 (start temperature producer)
  6. Start web dashboard: cd ../site && npm start

OPTION 3: Individual Testing
  - Test specific components one by one
  - Useful for development and debugging
EOF

pause

print_section "Available Commands"
cat << EOF
BUILD COMMANDS:
  ./run.sh build                 - Build Java application

PRODUCER COMMANDS:
  ./run.sh spo2 [delay]         - Start SPO2 producer
  ./run.sh temp [delay]         - Start temperature producer  
  ./run.sh vfc [delay]          - Start heart rate producer
  ./run.sh vitesse [delay]      - Start speed producer
  ./run.sh all-producers        - Start all producers

CONSUMER COMMANDS:
  ./run.sh consumer             - Start emergency consumer
  ./run.sh main                 - Start main monitoring system

DOCKER COMMANDS:
  ./run.sh docker-up            - Start all Docker services
  ./run.sh docker-down          - Stop all Docker services
  ./run.sh logs                 - View Docker logs

EXAMPLES:
  ./run.sh spo2 3              # SPO2 readings every 3 seconds
  ./run.sh temp 5              # Temperature every 5 seconds
  ./run.sh docker-up           # Complete system startup
EOF

pause

print_section "System Architecture"
cat << EOF
MESSAGE FLOW:
1. Producers → Generate vital sign data (JSON format)
2. RabbitMQ → Route messages using topic exchanges
3. Consumers → Process messages and detect alerts
4. Database → Store data for historical analysis
5. Web Dashboard → Display real-time data

JSON MESSAGE FORMAT:
{
  "type": "SPO2",
  "data": 95.0,
  "unit": "%",
  "timestamp": 1640995200000,
  "patientId": "PATIENT_001",
  "deviceId": "SPO2_SENSOR_001"
}

DATABASE SCHEMA:
- vital_signs: All readings with timestamps
- alerts: Critical conditions requiring attention
- patients: Patient information
- devices: Medical device tracking
EOF

pause

print_section "Alert System"
cat << EOF
ALERT CONDITIONS:
┌─────────────┬──────────────┬─────────────────┐
│ Metric      │ Normal Range │ Alert Condition │
├─────────────┼──────────────┼─────────────────┤
│ SPO2        │ 94-100%      │ <90% or >100%   │
│ Temperature │ 36.5-37.5°C  │ <36°C or >38°C  │
│ Heart Rate  │ 60-100 bpm   │ <60 or >100 bpm │
│ Speed       │ 0-120 km/h   │ >120 km/h       │
└─────────────┴──────────────┴─────────────────┘

ALERT TYPES:
- LOW: Below normal range
- HIGH: Above normal range
- CRITICAL: Dangerous levels requiring immediate attention

NOTIFICATION METHODS:
- Real-time web dashboard alerts
- Database logging for audit trail
- Console alerts for medical staff
- Emergency protocol activation
EOF

pause

print_section "Monitoring & Access Points"
cat << EOF
WEB INTERFACES:
📊 Dashboard: http://localhost:3000
   - Real-time vital signs display
   - Alert notifications
   - Patient status overview
   - Historical data visualization

🐰 RabbitMQ Management: http://localhost:15672
   - Username: guest / Password: guest
   - Message queue monitoring
   - Exchange and routing management

🗄️ Database: localhost:3306
   - Username: root / Password: root
   - Database: jaguar_metrics
   - Direct SQL access for analysis

LOG FILES:
- logs/jaguar-metrics.log: Application logs
- logs/alerts.log: Alert-only logs
- Docker logs: docker-compose logs
EOF

pause

print_section "Getting Started Now"
cat << EOF
RECOMMENDED STARTUP SEQUENCE:

1. Start the complete system:
   ./run.sh docker-up

2. Wait for services to initialize (30-60 seconds)

3. Access the web dashboard:
   http://localhost:3000

4. Watch real-time vital signs and alerts!

ALTERNATIVE (Local Development):
1. ./run.sh build
2. ./run.sh main &
3. ./run.sh spo2 3 &
4. ./run.sh temp 4 &
5. cd ../site && npm install && npm start

The system will immediately start generating simulated medical data
with 70% normal readings and 30% abnormal readings for testing alerts.
EOF

pause

print_section "Troubleshooting"
cat << EOF
COMMON ISSUES:

❌ "Connection Refused"
   - Check if RabbitMQ/MySQL are running
   - Verify ports 5672, 3306, 3000 are available

❌ "Build Failures"  
   - Ensure Java 17+ and Maven are installed
   - Check PATH environment variables

❌ "Docker Issues"
   - Ensure Docker daemon is running
   - Try: docker-compose down && docker-compose up

❌ "No Data in Dashboard"
   - Check if producers are running
   - Verify RabbitMQ connections
   - Check browser console for errors

GETTING HELP:
- Check logs: ./run.sh logs
- Verify services: docker-compose ps  
- Test connectivity: telnet localhost 5672
EOF

echo ""
echo "🚀 Ready to start? Run one of these commands:"
echo ""
echo "   ./run.sh docker-up     # Complete system (recommended)"
echo "   ./run.sh build         # Local development build"
echo "   ./run.sh --help        # Show all available commands"
echo ""
echo "Happy monitoring! 🏥"
