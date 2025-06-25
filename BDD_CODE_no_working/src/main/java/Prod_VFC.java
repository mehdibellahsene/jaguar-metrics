package main.java;

import com.rabbitmq.client.Channel;
import com.rabbitmq.client.Connection;
import com.rabbitmq.client.ConnectionFactory;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.Random;

public class Prod_VFC {
    private static final Logger logger = LoggerFactory.getLogger(Prod_VFC.class);
    
    private static final String EXCHANGE_NAME = "logs";
    private static final String ROUTING_KEY = "logs.vital.vfc";
    private static final String BROKER_HOST = System.getenv("BROKER_HOST") != null ? System.getenv("BROKER_HOST") : "localhost";
    private static final Random random = new Random();

    public static int generateHeartRate() {
        // 70% chance to generate a normal heart rate
        if (random.nextDouble() < 0.7) {
            // Generate a heart rate in the normal range (60 to 100 inclusive)
            return 60 + random.nextInt(41);
        } else {
            // 30% chance to generate an abnormal heart rate
            if (random.nextBoolean()) {
                // Generate a low abnormal heart rate, e.g., 40 to 59
                return 40 + random.nextInt(20);
            } else {
                // Generate a high abnormal heart rate, e.g., 101 to 140
                return 101 + random.nextInt(40);
            }
        }
    }

    public static void main(String[] argv) throws Exception {
        ConnectionFactory factory = new ConnectionFactory();
        factory.setHost(BROKER_HOST);
        
        try (Connection connection = factory.newConnection(); 
             Channel channel = connection.createChannel()) {
            
            channel.exchangeDeclare(EXCHANGE_NAME, "topic");

            int heartRate = generateHeartRate();
            VitalSignMessage message = new VitalSignMessage("VFC", heartRate, "bpm");
            message.setDeviceId("ECG_MONITOR_001");
            
            String jsonMessage = message.toJson();
            
            logger.info("Routing key: {} ; message: {}", ROUTING_KEY, jsonMessage);

            channel.basicPublish(EXCHANGE_NAME, ROUTING_KEY, null, jsonMessage.getBytes("UTF-8"));
            logger.info("[x] Sent heart rate reading: {} bpm (Alert: {})", heartRate, message.isAlert());
        } catch (Exception e) {
            logger.error("Error publishing heart rate message", e);
            throw e;
        }
    }
}
