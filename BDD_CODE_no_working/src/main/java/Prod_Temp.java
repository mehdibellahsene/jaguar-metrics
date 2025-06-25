package main.java;

import com.rabbitmq.client.Channel;
import com.rabbitmq.client.Connection;
import com.rabbitmq.client.ConnectionFactory;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.Random;

public class Prod_Temp {
    private static final Logger logger = LoggerFactory.getLogger(Prod_Temp.class);
    
    private static final String EXCHANGE_NAME = "logs";
    private static final String ROUTING_KEY = "logs.vital.temp";
    private static final String BROKER_HOST = System.getenv("BROKER_HOST") != null ? System.getenv("BROKER_HOST") : "localhost";
    private static final Random random = new Random();

    public static double generateTemperature() {
        // 90% chance to generate a normal temperature
        if (random.nextDouble() < 0.9) {
            // Generate a temperature in the normal range (36.5 to 37.5 inclusive)
            return 36.5 + (37.5 - 36.5) * random.nextDouble();
        } else {
            // 10% chance to generate an abnormal temperature
            if (random.nextBoolean()) {
                // Generate a high abnormal temperature, e.g., 38.1 to 40.0
                return 38.1 + (40.0 - 38.1) * random.nextDouble();
            } else {
                // Generate a low abnormal temperature, e.g., 34.0 to 36.0
                return 34.0 + (36.0 - 34.0) * random.nextDouble();
            }
        }
    }

    public static void main(String[] argv) throws Exception {
        ConnectionFactory factory = new ConnectionFactory();
        factory.setHost(BROKER_HOST);
        
        try (Connection connection = factory.newConnection(); 
             Channel channel = connection.createChannel()) {
            
            channel.exchangeDeclare(EXCHANGE_NAME, "topic");

            double tempValue = generateTemperature();
            VitalSignMessage message = new VitalSignMessage("TEMP", tempValue, "°C");
            message.setDeviceId("TEMP_SENSOR_001");
            
            String jsonMessage = message.toJson();
            
            logger.info("Routing key: {} ; message: {}", ROUTING_KEY, jsonMessage);

            channel.basicPublish(EXCHANGE_NAME, ROUTING_KEY, null, jsonMessage.getBytes("UTF-8"));
            logger.info("[x] Sent temperature reading: {:.2f}°C (Alert: {})", tempValue, message.isAlert());
        } catch (Exception e) {
            logger.error("Error publishing temperature message", e);
            throw e;
        }
    }
}
