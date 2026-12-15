# Multi-stage build for Java application
FROM maven:3.9-eclipse-temurin-17 AS builder

# Set working directory
WORKDIR /app

# Copy pom.xml and download dependencies
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source code
COPY src ./src

# Build the application
RUN mvn clean package -DskipTests

# Runtime stage
FROM eclipse-temurin:17-jre

# Install utilities
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy the JAR from builder stage
COPY --from=builder /app/target/RabbitMQ-PubSub-0.0.1-jar-with-dependencies.jar app.jar

# Create logs directory
RUN mkdir -p logs

# Add healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=60s --retries=3 \
  CMD curl -f http://localhost:8080/health || exit 1

# Expose port for health check
EXPOSE 8080

# Run the main consumer application
ENTRYPOINT ["java", "-cp", "app.jar", "main.java.Main_urgence"]
