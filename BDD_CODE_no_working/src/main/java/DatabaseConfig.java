package main.java;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Statement;

public class DatabaseConfig {
    private static final Logger logger = LoggerFactory.getLogger(DatabaseConfig.class);
    private static HikariDataSource dataSource;
    
    private static final String DB_HOST = System.getenv("DB_HOST") != null ? System.getenv("DB_HOST") : "localhost";
    private static final String DB_PORT = System.getenv("DB_PORT") != null ? System.getenv("DB_PORT") : "3306";
    private static final String DB_NAME = System.getenv("DB_NAME") != null ? System.getenv("DB_NAME") : "jaguar_metrics";
    private static final String DB_USER = System.getenv("DB_USER") != null ? System.getenv("DB_USER") : "root";
    private static final String DB_PASSWORD = System.getenv("DB_PASSWORD") != null ? System.getenv("DB_PASSWORD") : "root";
    
    static {
        try {
            initializeDataSource();
            createTablesIfNotExist();
        } catch (Exception e) {
            logger.error("Failed to initialize database", e);
        }
    }
    
    private static void initializeDataSource() {
        HikariConfig config = new HikariConfig();
        config.setJdbcUrl(String.format("jdbc:mysql://%s:%s/%s?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", 
                          DB_HOST, DB_PORT, DB_NAME));
        config.setUsername(DB_USER);
        config.setPassword(DB_PASSWORD);
        config.setDriverClassName("com.mysql.cj.jdbc.Driver");
        
        // Connection pool settings
        config.setMaximumPoolSize(10);
        config.setMinimumIdle(2);
        config.setConnectionTimeout(30000);
        config.setIdleTimeout(600000);
        config.setMaxLifetime(1800000);
        
        dataSource = new HikariDataSource(config);
        logger.info("Database connection pool initialized successfully");
    }
    
    public static Connection getConnection() throws SQLException {
        return dataSource.getConnection();
    }
    
    private static void createTablesIfNotExist() {
        String createVitalSignsTable = """
            CREATE TABLE IF NOT EXISTS vital_signs (
                id BIGINT PRIMARY KEY AUTO_INCREMENT,
                timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                patient_id VARCHAR(50),
                metric_type ENUM('TEMP', 'SPO2', 'VFC', 'VITESSE') NOT NULL,
                value DOUBLE NOT NULL,
                unit VARCHAR(10),
                is_alert BOOLEAN DEFAULT FALSE,
                routing_key VARCHAR(100),
                raw_message TEXT,
                INDEX idx_timestamp (timestamp),
                INDEX idx_patient_metric (patient_id, metric_type),
                INDEX idx_alert (is_alert)
            )
        """;
        
        String createAlertsTable = """
            CREATE TABLE IF NOT EXISTS alerts (
                id BIGINT PRIMARY KEY AUTO_INCREMENT,
                timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                patient_id VARCHAR(50),
                metric_type ENUM('TEMP', 'SPO2', 'VFC', 'VITESSE') NOT NULL,
                value DOUBLE NOT NULL,
                threshold_value DOUBLE,
                alert_type ENUM('LOW', 'HIGH', 'CRITICAL') NOT NULL,
                status ENUM('ACTIVE', 'ACKNOWLEDGED', 'RESOLVED') DEFAULT 'ACTIVE',
                message TEXT,
                INDEX idx_timestamp (timestamp),
                INDEX idx_patient (patient_id),
                INDEX idx_status (status)
            )
        """;
        
        try (Connection conn = getConnection();
             Statement stmt = conn.createStatement()) {
            
            stmt.execute(createVitalSignsTable);
            stmt.execute(createAlertsTable);
            logger.info("Database tables created successfully");
            
        } catch (SQLException e) {
            logger.error("Failed to create database tables", e);
        }
    }
    
    public static void close() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
            logger.info("Database connection pool closed");
        }
    }
}
