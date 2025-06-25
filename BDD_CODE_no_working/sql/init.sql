-- Jaguar Metrics Database Initialization
CREATE DATABASE IF NOT EXISTS jaguar_metrics;
USE jaguar_metrics;

-- Create vital_signs table
CREATE TABLE IF NOT EXISTS vital_signs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    patient_id VARCHAR(50) NOT NULL DEFAULT 'PATIENT_001',
    metric_type ENUM('TEMP', 'SPO2', 'VFC', 'VITESSE') NOT NULL,
    value DOUBLE NOT NULL,
    unit VARCHAR(10),
    is_alert BOOLEAN DEFAULT FALSE,
    routing_key VARCHAR(100),
    raw_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_timestamp (timestamp),
    INDEX idx_patient_metric (patient_id, metric_type),
    INDEX idx_alert (is_alert),
    INDEX idx_created_at (created_at)
);

-- Create alerts table
CREATE TABLE IF NOT EXISTS alerts (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    patient_id VARCHAR(50) NOT NULL DEFAULT 'PATIENT_001',
    metric_type ENUM('TEMP', 'SPO2', 'VFC', 'VITESSE') NOT NULL,
    value DOUBLE NOT NULL,
    threshold_value DOUBLE,
    alert_type ENUM('LOW', 'HIGH', 'CRITICAL') NOT NULL,
    status ENUM('ACTIVE', 'ACKNOWLEDGED', 'RESOLVED') DEFAULT 'ACTIVE',
    message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP NULL,
    INDEX idx_timestamp (timestamp),
    INDEX idx_patient (patient_id),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
);

-- Create patients table for future extensibility
CREATE TABLE IF NOT EXISTS patients (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    age INT,
    medical_record_number VARCHAR(50),
    room_number VARCHAR(20),
    status ENUM('ACTIVE', 'DISCHARGED', 'TRANSFERRED') DEFAULT 'ACTIVE',
    admitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_admitted_at (admitted_at)
);

-- Create devices table for tracking monitoring devices
CREATE TABLE IF NOT EXISTS devices (
    id VARCHAR(50) PRIMARY KEY,
    device_type ENUM('SPO2_SENSOR', 'TEMP_SENSOR', 'ECG_MONITOR', 'GPS_TRACKER') NOT NULL,
    patient_id VARCHAR(50),
    status ENUM('ACTIVE', 'INACTIVE', 'MAINTENANCE') DEFAULT 'ACTIVE',
    last_reading_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE SET NULL,
    INDEX idx_patient (patient_id),
    INDEX idx_status (status)
);

-- Insert default patient
INSERT IGNORE INTO patients (id, name, age, medical_record_number, room_number) 
VALUES ('PATIENT_001', 'John Doe', 45, 'MRN-001', 'ICU-001');

-- Insert default devices
INSERT IGNORE INTO devices (id, device_type, patient_id) VALUES 
('SPO2_SENSOR_001', 'SPO2_SENSOR', 'PATIENT_001'),
('TEMP_SENSOR_001', 'TEMP_SENSOR', 'PATIENT_001'),
('ECG_MONITOR_001', 'ECG_MONITOR', 'PATIENT_001'),
('GPS_TRACKER_001', 'GPS_TRACKER', 'PATIENT_001');

-- Create view for latest vital signs
CREATE OR REPLACE VIEW latest_vital_signs AS
SELECT 
    patient_id,
    metric_type,
    value,
    unit,
    is_alert,
    timestamp,
    ROW_NUMBER() OVER (PARTITION BY patient_id, metric_type ORDER BY timestamp DESC) as rn
FROM vital_signs
HAVING rn = 1;

-- Create view for active alerts
CREATE OR REPLACE VIEW active_alerts AS
SELECT 
    a.*,
    p.name as patient_name,
    p.room_number
FROM alerts a
JOIN patients p ON a.patient_id = p.id
WHERE a.status = 'ACTIVE'
ORDER BY a.timestamp DESC;

-- Create stored procedure for alert statistics
DELIMITER //
CREATE PROCEDURE GetAlertStatistics(IN patient_id_param VARCHAR(50))
BEGIN
    SELECT 
        metric_type,
        COUNT(*) as total_alerts,
        COUNT(CASE WHEN alert_type = 'CRITICAL' THEN 1 END) as critical_alerts,
        COUNT(CASE WHEN status = 'ACTIVE' THEN 1 END) as active_alerts,
        MAX(timestamp) as latest_alert
    FROM alerts 
    WHERE patient_id = IFNULL(patient_id_param, patient_id)
    GROUP BY metric_type
    ORDER BY total_alerts DESC;
END //
DELIMITER ;
