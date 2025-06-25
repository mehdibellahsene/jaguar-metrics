# Jaguar Metrics - Medical Monitoring System

A comprehensive real-time medical monitoring system that tracks vital signs and alerts medical staff to critical conditions. The system uses RabbitMQ for message passing, MySQL for data persistence, and provides a real-time web dashboard.

## 🏥 System Overview

The Jaguar Metrics system consists of:

- **Producers**: Generate simulated medical device data (SPO2, Temperature, Heart Rate, Speed/Movement)
- **Consumers**: Process vital sign data and detect emergency conditions
- **Database**: Store historical data and alerts
- **Web Dashboard**: Real-time visualization of vital signs

## 🚀 Features

- ✅ Real-time vital sign monitoring
- ⚠️ Automatic alert detection for critical values
- 📊 Historical data storage and retrieval
- 🌐 Web-based dashboard with live updates
- 🐳 Docker support for easy deployment
- 📱 Responsive web interface
- 🔔 Emergency notification system
- 📈 Data analytics and reporting

## 📋 Prerequisites

### Local Development
- Java 17 or higher
- Maven 3.6+
- MySQL 8.0+
- RabbitMQ 3.8+
- Node.js 18+ (for web dashboard)

### Docker Deployment
- Docker
- Docker Compose

## 🛠️ Installation & Setup

### Option 1: Docker Deployment (Recommended)

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd jaguar-metrics/BDD_CODE_no_working
   ```

2. **Start all services**
   ```bash
   # Windows
   run.bat docker-up
   
   # Linux/Mac
   ./run.sh docker-up
   ```

3. **Access the applications**
   - Web Dashboard: http://localhost:3000
   - RabbitMQ Management: http://localhost:15672 (guest/guest)
   - MySQL: localhost:3306 (root/root)

### Option 2: Local Development

1. **Setup RabbitMQ**
   ```bash
   # Install and start RabbitMQ
   # Enable management plugin
   rabbitmq-plugins enable rabbitmq_management
   ```

2. **Setup MySQL**
   ```sql
   CREATE DATABASE jaguar_metrics;
   -- Tables will be created automatically
   ```

3. **Build the application**
   ```bash
   # Windows
   run.bat build
   
   # Linux/Mac
   ./run.sh build
   ```

4. **Start components separately**
   ```bash
   # Start consumer (in one terminal)
   run.bat main
   
   # Start producers (in separate terminals)
   run.bat spo2 3      # SPO2 every 3 seconds
   run.bat temp 4      # Temperature every 4 seconds
   run.bat vfc 2       # Heart rate every 2 seconds
   run.bat vitesse 5   # Speed every 5 seconds
   
   # Start web dashboard
   cd ../site
   npm install
   npm start
   ```

## 📊 Components

### Producers

#### SPO2 Producer (`Prod_SPO2`)
- Generates blood oxygen saturation readings (70-100%)
- Normal range: 94-100%
- Alert threshold: <90%

#### Temperature Producer (`Prod_Temp`)
- Generates body temperature readings (34-40°C)
- Normal range: 36.5-37.5°C
- Alert thresholds: <36°C or >38°C

#### Heart Rate Producer (`Prod_VFC`)
- Generates heart rate readings (40-140 bpm)
- Normal range: 60-100 bpm
- Alert thresholds: <60 bpm or >100 bpm

#### Speed Producer (`Prod_Vitesse`)
- Generates movement/speed readings (0-120 km/h)
- Emergency threshold: >120 km/h

### Consumers

#### Emergency Consumer (`Cons_urgence`)
- Monitors all vital signs for emergency conditions
- Logs critical alerts
- Triggers emergency protocols

#### Main Consumer (`Main_urgence`)
- Processes all messages
- Stores data in database
- Handles both JSON and legacy message formats

## 🗄️ Database Schema

### Tables

- **vital_signs**: Stores all vital sign readings
- **alerts**: Stores alert conditions and their status
- **patients**: Patient information
- **devices**: Medical device tracking

### Key Features
- Automatic table creation
- Alert detection and storage
- Historical data retention
- Patient tracking

## 🌐 Web Dashboard

The web dashboard provides:
- Real-time vital sign display
- Alert notifications
- Historical data visualization
- Patient status overview

Access at: http://localhost:3000

## ⚠️ Alert System

### Alert Conditions

| Metric | Normal Range | Alert Condition |
|--------|-------------|----------------|
| SPO2 | 94-100% | <90% or >100% |
| Temperature | 36.5-37.5°C | <36°C or >38°C |
| Heart Rate | 60-100 bpm | <60 bpm or >100 bpm |
| Speed | 0-120 km/h | >120 km/h |

### Alert Types
- **LOW**: Below normal range
- **HIGH**: Above normal range  
- **CRITICAL**: Dangerous levels requiring immediate attention

## 🔧 Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| BROKER_HOST | RabbitMQ hostname | localhost |
| DB_HOST | MySQL hostname | localhost |
| DB_PORT | MySQL port | 3306 |
| DB_NAME | Database name | jaguar_metrics |
| DB_USER | Database username | root |
| DB_PASSWORD | Database password | root |

### Message Format

The system uses JSON messages:
```json
{
  "type": "SPO2",
  "data": 95.0,
  "unit": "%",
  "timestamp": 1640995200000,
  "patientId": "PATIENT_001",
  "deviceId": "SPO2_SENSOR_001"
}
```

## 📝 Usage Examples

### Starting Individual Components

```bash
# Build the application
run.bat build

# Start emergency monitoring
run.bat main

# Start SPO2 producer (every 3 seconds)
run.bat spo2 3

# Start temperature producer (every 4 seconds)  
run.bat temp 4

# Start heart rate producer (every 2 seconds)
run.bat vfc 2

# Start speed producer (every 5 seconds)
run.bat vitesse 5
```

### Docker Commands

```bash
# Start all services
run.bat docker-up

# Stop all services
run.bat docker-down

# View logs
run.bat logs
```

## 🔍 Monitoring & Logs

### Log Files
- `logs/jaguar-metrics.log`: Application logs
- `logs/alerts.log`: Alert-only logs

### Monitoring Endpoints
- RabbitMQ Management: http://localhost:15672
- Application logs: `docker-compose logs`

## 🧪 Testing

The system includes simulated data that generates:
- 70% normal readings
- 30% abnormal readings (for testing alerts)

## 🛡️ Security Considerations

- Change default database passwords in production
- Configure RabbitMQ authentication
- Use HTTPS for web dashboard in production
- Implement proper network security

## 🔄 Message Flow

1. **Producers** generate vital sign data
2. **RabbitMQ** routes messages using topic exchanges
3. **Consumers** process messages and detect alerts
4. **Database** stores all data for historical analysis
5. **Web Dashboard** displays real-time data

## 📈 Scaling

The system supports horizontal scaling:
- Multiple producer instances
- Load-balanced consumers
- Database clustering
- Multiple web dashboard instances

## 🐛 Troubleshooting

### Common Issues

1. **Connection Refused**
   - Check if RabbitMQ/MySQL are running
   - Verify connection settings

2. **Build Failures**
   - Ensure Maven is installed
   - Check Java version (requires Java 17+)

3. **Docker Issues**
   - Ensure Docker is running
   - Check port availability (3306, 5672, 15672, 3000)

### Getting Help

1. Check application logs: `logs/jaguar-metrics.log`
2. Check Docker logs: `docker-compose logs`
3. Verify service health: `docker-compose ps`

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🔗 Related Documentation

- [RabbitMQ Documentation](https://www.rabbitmq.com/documentation.html)
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [Docker Documentation](https://docs.docker.com/)

---

**Jaguar Metrics Team** - Medical Monitoring Solutions