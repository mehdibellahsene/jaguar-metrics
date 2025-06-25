package main.java;

import com.rabbitmq.client.Channel;
import com.rabbitmq.client.Connection;
import com.rabbitmq.client.ConnectionFactory;
import com.rabbitmq.client.DeliverCallback;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class Main_urgence {
    private static final Logger logger = LoggerFactory.getLogger(Main_urgence.class);
    
    private static final String BROKER_HOST = System.getenv("BROKER_HOST") != null ? System.getenv("BROKER_HOST") : "localhost";
    private static final String EXCHANGE_NAME = "logs";

    public static void main(String[] argv) throws Exception {
        // Initialize database connection
        try {
            DatabaseConfig.getConnection().close(); // Test database connectivity
            logger.info("Database connection verified successfully");
        } catch (Exception e) {
            logger.error("Database connection failed. Please check your database configuration.", e);
            System.exit(1);
        }

        // Connect to RabbitMQ broker
        ConnectionFactory factory = new ConnectionFactory();
        factory.setHost(BROKER_HOST);
        
        try (Connection connection = factory.newConnection();
             Channel channel = connection.createChannel()) {
            
            // Declare the exchange
            channel.exchangeDeclare(EXCHANGE_NAME, "topic");
            String queueName = channel.queueDeclare().getQueue();
            
            // Bind to all message types
            channel.queueBind(queueName, EXCHANGE_NAME, "#");
            
            logger.info("[*] Emergency monitoring system started. Waiting for messages...");
            logger.info("[*] To exit, press CTRL+C");

            // Callback to handle received messages
            DeliverCallback deliverCallback = (consumerTag, delivery) -> {
                String message = new String(delivery.getBody(), "UTF-8");
                String routingKey = delivery.getEnvelope().getRoutingKey();
                
                logger.info("[x] Received message from '{}': '{}'", routingKey, message);
                
                try {
                    // Try to parse as JSON first
                    VitalSignMessage vitalSign = VitalSignMessage.fromJson(message);
                    
                    if (vitalSign != null) {
                        // Handle structured JSON message
                        logger.info("Processing vital sign: {} = {} {} for patient {}", 
                                  vitalSign.getType(), vitalSign.getData(), vitalSign.getUnit(), vitalSign.getPatientId());
                        
                        if (vitalSign.isAlert()) {
                            logger.warn("⚠️  ALERT CONDITION DETECTED: {} = {} {}", 
                                      vitalSign.getType(), vitalSign.getData(), vitalSign.getUnit());
                        }
                        
                        // Insert into database using new method
                        Cons_BDD_insert.insertVitalSign(vitalSign, routingKey);
                    } else {
                        // Handle legacy string message format
                        logger.info("Processing legacy message format: {}", message);
                        Cons_BDD_insert.insertIntoDatabase(message);
                    }
                    
                } catch (Exception e) {
                    logger.error("Error processing message: {}", message, e);
                }
            };

            // Start consuming messages
            channel.basicConsume(queueName, true, deliverCallback, consumerTag -> {
                logger.info("Consumer cancelled: {}", consumerTag);
            });

            // Add shutdown hook
            Runtime.getRuntime().addShutdownHook(new Thread(() -> {
                logger.info("Shutting down emergency monitoring system...");
                DatabaseConfig.close();
            }));

            // Keep the application running
            Thread.currentThread().join();
            
        } catch (Exception e) {
            logger.error("Error in main emergency monitoring system", e);
            throw e;
        }
    }
}