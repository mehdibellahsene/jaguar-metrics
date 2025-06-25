package main.java;

import com.rabbitmq.client.Channel;
import com.rabbitmq.client.Connection;
import com.rabbitmq.client.ConnectionFactory;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.Random;

public class Prod_Vitesse {
    private static final Logger logger = LoggerFactory.getLogger(Prod_Vitesse.class);
    
    private static final String EXCHANGE_NAME = "logs";
    private static final String ROUTING_KEY = "logs.vital.vitesse";
    private static final String BROKER_HOST = System.getenv("BROKER_HOST") != null ? System.getenv("BROKER_HOST") : "localhost";
    private static final Random random = new Random();

    public static double generateSpeed() {
        // 70% chance to generate a normal movement speed
        if (random.nextDouble() < 0.7) {
            // Generate a speed in the normal range (5 to 15 km/h for walking/jogging)
            return 5 + (15 - 5) * random.nextDouble();
        } else {
            // 30% chance to generate emergency or unusual speeds
            if (random.nextBoolean()) {
                // Generate emergency vehicle speed, e.g., 60 to 120 km/h
                return 60 + (120 - 60) * random.nextDouble();
            } else {
                // Generate very low speed or stationary, e.g., 0 to 5 km/h
                return 0 + (5 - 0) * random.nextDouble();
            }
        }
    }

    public static void main(String[] argv) throws Exception {
        ConnectionFactory factory = new ConnectionFactory();
        factory.setHost(BROKER_HOST);
        
        try (Connection connection = factory.newConnection(); 
             Channel channel = connection.createChannel()) {
            
            channel.exchangeDeclare(EXCHANGE_NAME, "topic");

            double speed = generateSpeed();
            VitalSignMessage message = new VitalSignMessage("VITESSE", speed, "km/h");
            message.setDeviceId("GPS_TRACKER_001");
            
            String jsonMessage = message.toJson();
            
            logger.info("Routing key: {} ; message: {}", ROUTING_KEY, jsonMessage);

            channel.basicPublish(EXCHANGE_NAME, ROUTING_KEY, null, jsonMessage.getBytes("UTF-8"));
            logger.info("[x] Sent speed reading: {:.2f} km/h (Alert: {})", speed, message.isAlert());
        } catch (Exception e) {
            logger.error("Error publishing speed message", e);
            throw e;
        }
    }
}
