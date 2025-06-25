package main.java;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Timestamp;

public class Cons_BDD_insert {
    private static final Logger logger = LoggerFactory.getLogger(Cons_BDD_insert.class);

    public static void insertVitalSign(VitalSignMessage message, String routingKey) {
        String insertVitalSignSQL = """
            INSERT INTO vital_signs (patient_id, metric_type, value, unit, is_alert, routing_key, raw_message, timestamp) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """;
        
        String insertAlertSQL = """
            INSERT INTO alerts (patient_id, metric_type, value, alert_type, message, timestamp) 
            VALUES (?, ?, ?, ?, ?, ?)
        """;

        try (Connection connection = DatabaseConfig.getConnection()) {
            connection.setAutoCommit(false);
            
            try {
                // Insert vital sign data
                try (PreparedStatement vitalStmt = connection.prepareStatement(insertVitalSignSQL)) {
                    vitalStmt.setString(1, message.getPatientId());
                    vitalStmt.setString(2, message.getType().toUpperCase());
                    vitalStmt.setDouble(3, message.getData());
                    vitalStmt.setString(4, message.getUnit());
                    vitalStmt.setBoolean(5, message.isAlert());
                    vitalStmt.setString(6, routingKey);
                    vitalStmt.setString(7, message.toJson());
                    vitalStmt.setTimestamp(8, new Timestamp(message.getTimestamp()));
                    
                    int vitalRowsAffected = vitalStmt.executeUpdate();
                    logger.info("Inserted {} vital sign record for patient {}: {} = {} {}", 
                              vitalRowsAffected, message.getPatientId(), message.getType(), 
                              message.getData(), message.getUnit());
                }
                
                // Insert alert if necessary
                if (message.isAlert()) {
                    try (PreparedStatement alertStmt = connection.prepareStatement(insertAlertSQL)) {
                        alertStmt.setString(1, message.getPatientId());
                        alertStmt.setString(2, message.getType().toUpperCase());
                        alertStmt.setDouble(3, message.getData());
                        alertStmt.setString(4, determineAlertType(message));
                        alertStmt.setString(5, createAlertMessage(message));
                        alertStmt.setTimestamp(6, new Timestamp(message.getTimestamp()));
                        
                        int alertRowsAffected = alertStmt.executeUpdate();
                        logger.warn("ALERT: Inserted {} alert record for patient {}: {} = {} {} ({})", 
                                  alertRowsAffected, message.getPatientId(), message.getType(), 
                                  message.getData(), message.getUnit(), determineAlertType(message));
                    }
                }
                
                connection.commit();
                
            } catch (SQLException e) {
                connection.rollback();
                throw e;
            }
            
        } catch (SQLException e) {
            logger.error("Database error while inserting vital sign: {}", e.getMessage(), e);
        }
    }
    
    private static String determineAlertType(VitalSignMessage message) {
        double value = message.getData();
        String type = message.getType().toLowerCase();
        
        switch (type) {
            case "spo2":
                if (value < 85) return "CRITICAL";
                if (value < 90) return "LOW";
                if (value > 100) return "HIGH";
                break;
            case "vfc":
                if (value < 50 || value > 120) return "CRITICAL";
                if (value < 60 || value > 100) return value < 60 ? "LOW" : "HIGH";
                break;
            case "temp":
                if (value < 35.0 || value > 39.0) return "CRITICAL";
                if (value < 36.0 || value > 38.0) return value < 36.0 ? "LOW" : "HIGH";
                break;
            case "vitesse":
                if (value > 150) return "CRITICAL";
                if (value > 120) return "HIGH";
                break;
        }
        return "LOW";
    }
    
    private static String createAlertMessage(VitalSignMessage message) {
        return String.format("Alert for patient %s: %s value of %.2f %s is outside normal range", 
                           message.getPatientId(), message.getType().toUpperCase(), 
                           message.getData(), message.getUnit());
    }
    
    // Legacy method for backward compatibility
    public static void insertIntoDatabase(String data) {
        logger.warn("Using deprecated insertIntoDatabase method with raw string: {}", data);
        
        // Try to parse as JSON, fallback to simple parsing
        VitalSignMessage message = VitalSignMessage.fromJson(data);
        if (message == null) {
            // Try to parse simple format like "Prod_SPO2: 95 %"
            message = parseSimpleMessage(data);
        }
        
        if (message != null) {
            insertVitalSign(message, "legacy");
        } else {
            logger.error("Failed to parse message: {}", data);
        }
    }
    
    private static VitalSignMessage parseSimpleMessage(String data) {
        try {
            if (data.contains("Prod_SPO2:")) {
                String valueStr = data.replace("Prod_SPO2:", "").replace("%", "").trim();
                double value = Double.parseDouble(valueStr);
                return new VitalSignMessage("SPO2", value, "%");
            } else if (data.contains("Prod_Temp:")) {
                String valueStr = data.replace("Prod_Temp:", "").replace("°!", "").trim();
                double value = Double.parseDouble(valueStr);
                return new VitalSignMessage("TEMP", value, "°C");
            } else if (data.contains("Prod_VFC:")) {
                String valueStr = data.replace("Prod_VFC:", "").replace("bpm!", "").trim();
                double value = Double.parseDouble(valueStr);
                return new VitalSignMessage("VFC", value, "bpm");
            } else if (data.contains("Prod_Vitesse:")) {
                String valueStr = data.replace("Prod_Vitesse:", "").replace("km/h!", "").trim();
                double value = Double.parseDouble(valueStr);
                return new VitalSignMessage("VITESSE", value, "km/h");
            }
        } catch (NumberFormatException e) {
            logger.error("Failed to parse numeric value from message: {}", data, e);
        }
        return null;
    }
}
