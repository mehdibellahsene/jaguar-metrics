const express = require('express');
const path = require('path');
const http = require('http');
const socketIo = require('socket.io');
const amqp = require('amqplib');

const app = express();
const port = process.env.PORT || 3000;
const BROKER_HOST = process.env.BROKER_HOST || 'localhost';
const BROKER_PORT = process.env.BROKER_PORT || '5672';

// Configure Express
app.set('view engine', 'ejs');
app.use(express.static(path.join(__dirname, '/assets')));
app.set('views', path.join(__dirname, '/'));

// Initialize vital signs data
let vitalSigns = {
    temp: { value: 36.5, unit: '°C', timestamp: Date.now(), alert: false },
    bpm: { value: 75, unit: 'bpm', timestamp: Date.now(), alert: false },
    spo2: { value: 98, unit: '%', timestamp: Date.now(), alert: false },
    vitesse: { value: 0, unit: 'km/h', timestamp: Date.now(), alert: false }
};

let alertCount = 0;
let messageHistory = [];
const MAX_HISTORY = 50;

// Create HTTP server and Socket.IO
const server = http.createServer(app);
const io = socketIo(server, {
    cors: {
        origin: "*",
        methods: ["GET", "POST"]
    }
});

const EXCHANGE_NAME = 'logs';

async function consumeMessages() {
    try {
        const connection = await amqp.connect(`amqp://${BROKER_HOST}:${BROKER_PORT}`);
        const channel = await connection.createChannel();

        await channel.assertExchange(EXCHANGE_NAME, 'topic', { durable: false });
        const { queue } = await channel.assertQueue('', { exclusive: true });

        // Bind to all vital sign routing keys
        await channel.bindQueue(queue, EXCHANGE_NAME, 'logs.vital.*');
        await channel.bindQueue(queue, EXCHANGE_NAME, 'logs.temp');
        await channel.bindQueue(queue, EXCHANGE_NAME, 'logs.vitesse');

        console.log(`[*] Connected to RabbitMQ at ${BROKER_HOST}:${BROKER_PORT}`);
        console.log(`[*] Waiting for messages. To exit, press CTRL+C`);

        channel.consume(queue, (msg) => {
            if (msg) {
                const message = msg.content.toString('utf-8');
                const routingKey = msg.fields.routingKey;
                
                console.log(`[x] Received '${routingKey}': '${message}'`);
                
                try {
                    // Try to parse as JSON first
                    const parsedMessage = JSON.parse(message);
                    
                    if (parsedMessage.type && parsedMessage.data !== undefined) {
                        updateVitalSign(parsedMessage, routingKey);
                    } else {
                        console.warn('Message missing type or data fields:', parsedMessage);
                    }
                } catch (error) {
                    // If JSON parsing fails, try to parse legacy format
                    console.log('Parsing as legacy format:', message);
                    parseLegacyMessage(message, routingKey);
                }
            }
        }, { noAck: true });

        // Handle connection errors
        connection.on('error', (err) => {
            console.error('RabbitMQ connection error:', err);
            setTimeout(consumeMessages, 5000); // Retry after 5 seconds
        });

        connection.on('close', () => {
            console.warn('RabbitMQ connection closed. Attempting to reconnect...');
            setTimeout(consumeMessages, 5000); // Retry after 5 seconds
        });

    } catch (error) {
        console.error('Error connecting to RabbitMQ:', error.message);
        setTimeout(consumeMessages, 5000); // Retry after 5 seconds
    }
}

function updateVitalSign(parsedMessage, routingKey) {
    const type = parsedMessage.type.toLowerCase();
    const value = parseFloat(parsedMessage.data);
    const unit = parsedMessage.unit || '';
    const timestamp = parsedMessage.timestamp || Date.now();
    const isAlert = parsedMessage.isAlert || checkAlertCondition(type, value);
    
    // Map message types to frontend keys
    const typeMapping = {
        'temp': 'temp',
        'spo2': 'spo2', 
        'vfc': 'bpm',
        'vitesse': 'vitesse'
    };
    
    const frontendKey = typeMapping[type];
    
    if (frontendKey) {
        // Update vital signs data
        vitalSigns[frontendKey] = {
            value: value,
            unit: unit,
            timestamp: timestamp,
            alert: isAlert
        };
        
        // Update alert count
        if (isAlert) {
            alertCount++;
            console.log(`⚠️  ALERT: ${type.toUpperCase()} = ${value} ${unit}`);
        }
        
        // Add to message history
        messageHistory.unshift({
            type: type.toUpperCase(),
            value: value,
            unit: unit,
            timestamp: timestamp,
            alert: isAlert,
            routingKey: routingKey
        });
        
        // Keep only recent messages
        if (messageHistory.length > MAX_HISTORY) {
            messageHistory = messageHistory.slice(0, MAX_HISTORY);
        }
        
        // Emit to connected clients
        const updateData = {
            type: frontendKey,
            value: value,
            unit: unit,
            alert: isAlert,
            timestamp: timestamp,
            vitalSigns: vitalSigns,
            alertCount: alertCount,
            history: messageHistory.slice(0, 10) // Send only recent 10 messages
        };
        
        io.emit('vitalSignUpdate', updateData);
        console.log(`Updated ${frontendKey}: ${value} ${unit} (Alert: ${isAlert})`);
    }
}

function parseLegacyMessage(message, routingKey) {
    try {
        let type, value, unit;
        
        if (message.includes('Prod_SPO2:')) {
            type = 'spo2';
            value = parseFloat(message.replace('Prod_SPO2:', '').replace('%', '').trim());
            unit = '%';
        } else if (message.includes('Prod_Temp:')) {
            type = 'temp';
            value = parseFloat(message.replace('Prod_Temp:', '').replace('°!', '').trim());
            unit = '°C';
        } else if (message.includes('Prod_VFC:')) {
            type = 'bpm';
            value = parseFloat(message.replace('Prod_VFC:', '').replace('bpm!', '').trim());
            unit = 'bpm';
        } else if (message.includes('Prod_Vitesse:')) {
            type = 'vitesse';
            value = parseFloat(message.replace('Prod_Vitesse:', '').replace('km/h!', '').trim());
            unit = 'km/h';
        }
        
        if (type && !isNaN(value)) {
            const parsedMessage = {
                type: type,
                data: value,
                unit: unit,
                timestamp: Date.now()
            };
            updateVitalSign(parsedMessage, routingKey);
        }
    } catch (error) {
        console.error('Error parsing legacy message:', message, error);
    }
}

function checkAlertCondition(type, value) {
    switch (type.toLowerCase()) {
        case 'spo2':
            return value < 90 || value > 100;
        case 'vfc':
        case 'bpm':
            return value < 60 || value > 100;
        case 'temp':
            return value < 36.0 || value > 38.0;
        case 'vitesse':
            return value > 120;
        default:
            return false;
    }
}

// Routes
app.get('/', (req, res) => {
    const currentVitalSigns = {
        TEMP: vitalSigns.temp.value.toFixed(1),
        SPO2: Math.round(vitalSigns.spo2.value),
        BPM: Math.round(vitalSigns.bpm.value),
        VITESSE: vitalSigns.vitesse.value.toFixed(1),
        alert: alertCount > 0 ? 1 : 0,
        alertCount: alertCount,
        lastUpdate: new Date().toLocaleTimeString()
    };
    
    res.render('index', currentVitalSigns);
});

app.get('/api/status', (req, res) => {
    res.json({
        vitalSigns: vitalSigns,
        alertCount: alertCount,
        messageHistory: messageHistory.slice(0, 10),
        timestamp: Date.now()
    });
});

app.get('/health', (req, res) => {
    res.status(200).json({ 
        status: 'OK', 
        service: 'jaguar-web-dashboard',
        timestamp: Date.now(),
        uptime: process.uptime()
    });
});

// Socket.IO connection handling
io.on('connection', (socket) => {
    console.log('Client connected:', socket.id);
    
    // Send current state to newly connected client
    socket.emit('vitalSignUpdate', {
        vitalSigns: vitalSigns,
        alertCount: alertCount,
        history: messageHistory.slice(0, 10)
    });
    
    socket.on('disconnect', () => {
        console.log('Client disconnected:', socket.id);
    });
});

// Start the consumer
consumeMessages();

// Start the server
server.listen(port, () => {
    console.log(`🚀 Jaguar Metrics Web Server running on http://localhost:${port}`);
    console.log(`📊 Real-time vital signs monitoring dashboard`);
    console.log(`🔌 RabbitMQ: ${BROKER_HOST}:${BROKER_PORT}`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
    console.log('SIGTERM received, shutting down gracefully');
    server.close(() => {
        console.log('Server closed');
        process.exit(0);
    });
});

process.on('SIGINT', () => {
    console.log('SIGINT received, shutting down gracefully');
    server.close(() => {
        console.log('Server closed');
        process.exit(0);
    });
});