package main.java;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;

public class VitalSignMessage {
    @JsonProperty("type")
    private String type;
    
    @JsonProperty("data")
    private double data;
    
    @JsonProperty("unit")
    private String unit;
    
    @JsonProperty("timestamp")
    private long timestamp;
    
    @JsonProperty("patientId")
    private String patientId;
    
    @JsonProperty("deviceId")
    private String deviceId;
    
    private static final ObjectMapper mapper = new ObjectMapper();
    
    public VitalSignMessage() {
        this.timestamp = System.currentTimeMillis();
        this.patientId = "PATIENT_001"; // Default patient ID
    }
    
    public VitalSignMessage(String type, double data, String unit) {
        this();
        this.type = type;
        this.data = data;
        this.unit = unit;
    }
    
    // Getters and setters
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    
    public double getData() { return data; }
    public void setData(double data) { this.data = data; }
    
    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }
    
    public long getTimestamp() { return timestamp; }
    public void setTimestamp(long timestamp) { this.timestamp = timestamp; }
    
    public String getPatientId() { return patientId; }
    public void setPatientId(String patientId) { this.patientId = patientId; }
    
    public String getDeviceId() { return deviceId; }
    public void setDeviceId(String deviceId) { this.deviceId = deviceId; }
    
    public String toJson() {
        try {
            return mapper.writeValueAsString(this);
        } catch (JsonProcessingException e) {
            return "{\"error\":\"Failed to serialize message\"}";
        }
    }
    
    public static VitalSignMessage fromJson(String json) {
        try {
            return mapper.readValue(json, VitalSignMessage.class);
        } catch (JsonProcessingException e) {
            return null;
        }
    }
    
    public boolean isAlert() {
        switch (type.toLowerCase()) {
            case "spo2":
                return data < 90 || data > 100;
            case "vfc":
                return data < 60 || data > 100;
            case "temp":
                return data < 36.0 || data > 38.0;
            case "vitesse":
                return data > 120; // Assuming speed in km/h for emergency scenarios
            default:
                return false;
        }
    }
    
    @Override
    public String toString() {
        return String.format("VitalSignMessage{type='%s', data=%.2f, unit='%s', timestamp=%d, patientId='%s'}", 
                           type, data, unit, timestamp, patientId);
    }
}
