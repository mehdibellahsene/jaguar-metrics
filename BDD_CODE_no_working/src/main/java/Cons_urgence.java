package main.java;

import com.rabbitmq.client.Channel;
import com.rabbitmq.client.Connection;
import com.rabbitmq.client.ConnectionFactory;
import com.rabbitmq.client.DeliverCallback;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class Cons_urgence {
    private static final Logger logger = LoggerFactory.getLogger(Cons_urgence.class);
    
    private static final String EXCHANGE_NAME = "logs";
    private static final String BROKER_HOST = System.getenv("BROKER_HOST") != null ? System.getenv("BROKER_HOST") : "localhost";

    public static void main(String[] argv) throws Exception {
        ConnectionFactory factory = new ConnectionFactory();
        factory.setHost(BROKER_HOST);
        
        try (Connection connection = factory.newConnection();
             Channel channel = connection.createChannel()) {
            
            channel.exchangeDeclare(EXCHANGE_NAME, "topic");
            String queueName = channel.queueDeclare().getQueue();
            
            // Bind to all vital sign routing keys
            channel.queueBind(queueName, EXCHANGE_NAME, "logs.vital.*");
            
            logger.info("[*] Waiting for urgent messages. To exit press CTRL+C");

            DeliverCallback deliverCallback = (consumerTag, delivery) -> {
                String message = new String(delivery.getBody(), "UTF-8");
                String routingKey = delivery.getEnvelope().getRoutingKey();
                
                logger.info("[x] Received '{}': '{}'", routingKey, message);
                
                // Parse the JSON message
                VitalSignMessage vitalSign = VitalSignMessage.fromJson(message);
                
                if (vitalSign != null) {
                    // Check if this is an urgent/alert condition
                    if (vitalSign.isAlert()) {
                        logger.warn("🚨 URGENT ALERT: Patient {} - {} = {} {} (REQUIRES IMMEDIATE ATTENTION)", 
                                  vitalSign.getPatientId(), vitalSign.getType(), 
                                  vitalSign.getData(), vitalSign.getUnit());
                        
                        // Here you could implement additional urgent response logic:
                        // - Send notifications to medical staff
                        // - Trigger automated response systems
                        // - Log to priority monitoring systems
                        handleUrgentAlert(vitalSign, routingKey);
                    } else {
                        logger.info("✅ Normal reading: Patient {} - {} = {} {}", 
                                  vitalSign.getPatientId(), vitalSign.getType(), 
                                  vitalSign.getData(), vitalSign.getUnit());
                    }
                    
                    // Insert into database regardless of alert status
                    Cons_BDD_insert.insertVitalSign(vitalSign, routingKey);
                } else {
                    logger.error("Failed to parse vital sign message: {}", message);
                }
            };

            channel.basicConsume(queueName, true, deliverCallback, consumerTag -> {
                logger.info("Consumer cancelled: {}", consumerTag);
            });

            // Keep the consumer running
            logger.info("Emergency consumer is running. Press CTRL+C to exit.");
            Thread.currentThread().join();
            
        } catch (Exception e) {
            logger.error("Error in emergency consumer", e);
            throw e;
        }
    }
    
    private static void handleUrgentAlert(VitalSignMessage vitalSign, String routingKey) {
        // This method handles urgent alerts that require immediate attention
        logger.warn("🏥 EMERGENCY PROTOCOL ACTIVATED for Patient {}", vitalSign.getPatientId());
        
        // Example urgent response actions:
        switch (vitalSign.getType().toLowerCase()) {
            case "spo2":
                if (vitalSign.getData() < 85) {
                    logger.error("CRITICAL OXYGEN SATURATION: {}% - IMMEDIATE OXYGEN SUPPORT REQUIRED", vitalSign.getData());
                }
                break;
            case "vfc":
                if (vitalSign.getData() < 50) {
                    logger.error("CRITICAL BRADYCARDIA: {} bpm - CARDIAC ASSESSMENT REQUIRED", vitalSign.getData());
                } else if (vitalSign.getData() > 120) {
                    logger.error("CRITICAL TACHYCARDIA: {} bpm - CARDIAC ASSESSMENT REQUIRED", vitalSign.getData());
                }
                break;
            case "temp":
                if (vitalSign.getData() < 35.0) {
                    logger.error("CRITICAL HYPOTHERMIA: {}°C - WARMING PROTOCOL REQUIRED", vitalSign.getData());
                } else if (vitalSign.getData() > 39.0) {
                    logger.error("CRITICAL HYPERTHERMIA: {}°C - COOLING PROTOCOL REQUIRED", vitalSign.getData());
                }
                break;
            case "vitesse":
                if (vitalSign.getData() > 150) {
                    logger.error("CRITICAL SPEED DETECTED: {} km/h - EMERGENCY RESPONSE REQUIRED", vitalSign.getData());
                }
                break;
        }
        
        // Here you could add:
        // - Email/SMS notifications to medical staff
        // - Integration with hospital alert systems
        // - Automated response protocols
    }
}
