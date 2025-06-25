package main.java;

import com.rabbitmq.client.Channel;
import com.rabbitmq.client.Connection;
import com.rabbitmq.client.ConnectionFactory;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.Random;

public class Prod_SPO2 {
    private static final Logger logger = LoggerFactory.getLogger(Prod_SPO2.class);
    
    private static final String EXCHANGE_NAME = "logs";
    private static final String ROUTING_KEY = "logs.vital.spo2";
    private static final String BROKER_HOST = System.getenv("BROKER_HOST") != null ? System.getenv("BROKER_HOST") : "localhost";
    private static final Random random = new Random();

    public static int generateSpO2() {
        // 70% chance to generate a normal value
        if (random.nextDouble() < 0.7) {
            // Generate a value in the normal range (94 to 100 inclusive)
            return 94 + random.nextInt(7);
        } else {
            // 30% chance to generate abnormal values
            return 70 + random.nextInt(24); // Range 70-93
        }
    }

    public static void main(String[] argv) throws Exception {
        ConnectionFactory factory = new ConnectionFactory();
        factory.setHost(BROKER_HOST);
        
        try (Connection connection = factory.newConnection(); 
             Channel channel = connection.createChannel()) {
            
            channel.exchangeDeclare(EXCHANGE_NAME, "topic");

            int spo2Value = generateSpO2();
            VitalSignMessage message = new VitalSignMessage("SPO2", spo2Value, "%");
            message.setDeviceId("SPO2_SENSOR_001");
            
            String jsonMessage = message.toJson();
            
            logger.info("Routing key: {} ; message: {}", ROUTING_KEY, jsonMessage);

            channel.basicPublish(EXCHANGE_NAME, ROUTING_KEY, null, jsonMessage.getBytes("UTF-8"));
            logger.info("[x] Sent SPO2 reading: {}% (Alert: {})", spo2Value, message.isAlert());
        } catch (Exception e) {
            logger.error("Error publishing SPO2 message", e);
            throw e;
        }
    }
}
