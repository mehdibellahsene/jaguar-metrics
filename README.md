# 🏥 Jaguar Metrics - Medical Monitoring System

A comprehensive real-time medical monitoring system that tracks vital signs and alerts medical staff to critical conditions. The system uses **RabbitMQ** for message passing, **MySQL** for data persistence, and provides real-time web dashboards for monitoring.

## 🏗️ System Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Producers     │    │   RabbitMQ      │    │   Consumers     │
│                 │────│    Broker       │────│                 │
│ • SPO2          │    │                 │    │ • Main App      │
│ • Temperature   │    │ Message Queues  │    │ • Emergency     │
│ • Heart Rate    │    │ & Exchanges     │    │ • Database      │
│ • Movement      │    │                 │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                ┌─────────────────┼─────────────────┐
                │                 │                 │
        ┌───────▼──────┐  ┌──────▼──────┐  ┌──────▼──────┐
        │ Web Dashboard │  │   MySQL     │  │ Emergency   │
        │   (Port 3000) │  │ Database    │  │ App (3001)  │
        └──────────────┘  └─────────────┘  └─────────────┘
```

## 🚀 Features

- ✅ **Real-time vital sign monitoring** (SPO2, Temperature, Heart Rate, Movement)
- ⚠️ **Automatic alert detection** for critical values
- 📊 **Historical data storage** and retrieval
- 🌐 **Responsive web dashboards** with live updates
- 🐳 **Full Docker containerization** for easy deployment
- 📱 **Mobile-friendly interface**
- 🔔 **Emergency notification system**
- 📈 **Data analytics and reporting**
- 🏥 **Medical-grade monitoring standards**

## 📦 Components

### Infrastructure
- **MySQL 8.0**: Database for storing vital signs history
- **RabbitMQ**: Message broker for real-time communication
- **phpMyAdmin**: Database management interface

### Java Applications
- **Main App**: Consumer application with database integration
- **Producers**: SPO2, Temperature, Heart Rate, Movement data generators
- **Java Broker Apps**: Additional producer/consumer applications

### Web Applications
- **Web Dashboard** (Port 3000): Main monitoring interface
- **Emergency App** (Port 3001): Alert and notification system

## 🛠️ Quick Start

### Prerequisites
- Docker Desktop
- Docker Compose
- 8GB+ RAM recommended
- Ports 3000, 3001, 3306, 5672, 8080, 15672 available

### 🚀 Launch Everything (Windows)

```bash
# Clone the repository
git clone <repository-url>
cd jaguar-metrics

# Launch all services
./launch.bat
```

### 🚀 Launch Everything (Linux/macOS)

```bash
# Clone the repository
git clone <repository-url>
cd jaguar-metrics

# Make scripts executable
chmod +x *.sh

# Launch all services
./launch.sh
```

### 🌐 Access the Applications

After launching, you can access:

| Service | URL | Description |
|---------|-----|-------------|
| **Web Dashboard** | http://localhost:3000 | Main monitoring interface |
| **Emergency App** | http://localhost:3001 | Alert notifications |
| **RabbitMQ Management** | http://localhost:15672 | Message queue admin (guest/guest) |
| **phpMyAdmin** | http://localhost:8080 | Database management |

## 🔧 Management Commands

### Status Monitoring
```bash
# Check all services status
./status.bat        # Windows
./status.sh         # Linux/macOS

# View service logs
docker-compose logs -f web-dashboard
docker-compose logs -f urgence-app
docker-compose logs -f main-java-app
```

### Service Control
```bash
# Stop all services
./stop.bat          # Windows
./stop.sh           # Linux/macOS

# Restart specific service
docker-compose restart web-dashboard

# Rebuild and restart
docker-compose up --build -d
```

### Cleanup
```bash
# Stop and remove containers
docker-compose down

# Remove containers and volumes (⚠️ DATA LOSS)
docker-compose down -v

# Remove everything including images (⚠️ COMPLETE CLEANUP)
docker-compose down -v --rmi all
```

## 📊 Monitoring & Alerts

### Vital Signs Thresholds
- **SPO2**: Alert if < 90% or > 100%
- **Heart Rate**: Alert if < 60 bpm or > 100 bpm
- **Temperature**: Alert if < 36.0°C or > 38.0°C
- **Movement Speed**: Alert if > 120 km/h

### Real-time Features
- Live data streaming via WebSocket
- Automatic alert notifications
- Historical data charts
- Mobile-responsive design

## 🐳 Docker Architecture

The system uses a multi-container Docker setup with:

- **Networking**: Isolated bridge network for secure communication
- **Volumes**: Persistent storage for MySQL and RabbitMQ
- **Health Checks**: Automatic service health monitoring
- **Auto-restart**: Services restart automatically on failure
- **Dependency Management**: Services start in correct order

## 🔧 Development

### Local Development Setup
```bash
# Start infrastructure only
docker-compose up mysql rabbitmq phpmyadmin -d

# Run applications locally for development
cd site && npm install && npm start
cd urgence_app && npm install && npm start
```

### Building Individual Components
```bash
# Build specific service
docker-compose build web-dashboard

# Build without cache
docker-compose build --no-cache main-java-app
```

## 📁 Project Structure

```
jaguar-metrics/
├── docker-compose.yml           # Main orchestration file
├── launch.bat/sh               # Launch scripts
├── stop.bat/sh                 # Stop scripts
├── status.bat                  # Status monitoring
├── 
├── BDD_CODE_no_working/        # Java main application
│   ├── Dockerfile
│   ├── Dockerfile.producer
│   ├── src/                    # Java source code
│   └── sql/init.sql           # Database schema
│
├── java_apps_broker_cons_prod/ # Additional Java apps
│   ├── Dockerfile
│   └── src/                    # Java source code
│
├── site/                       # Web Dashboard
│   ├── Dockerfile
│   ├── index.js               # Main server
│   └── assets/                # Frontend assets
│
└── urgence_app/               # Emergency Application
    ├── Dockerfile
    └── index.js              # Emergency server
```

## 🚨 Troubleshooting

### Common Issues

1. **Port conflicts**: Check if ports 3000, 3001, 3306, 5672, 8080, 15672 are available
2. **Memory issues**: Ensure Docker has at least 4GB RAM allocated
3. **Service startup**: Wait 30-60 seconds for all services to fully initialize

### Debug Commands
```bash
# Check service health
docker-compose ps

# View service logs
docker-compose logs [service-name]

# Check resource usage
docker stats

# Access service shell
docker-compose exec web-dashboard sh
```

### Reset Everything
```bash
# Complete reset (⚠️ REMOVES ALL DATA)
docker-compose down -v --rmi all
docker system prune -af
./launch.bat  # or ./launch.sh
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make changes
4. Test with `docker-compose up --build`
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For issues and questions:
- Check the troubleshooting section
- Review service logs with `docker-compose logs`
- Open an issue in the repository

---

**Made with ❤️ for medical professionals and patients everywhere.**