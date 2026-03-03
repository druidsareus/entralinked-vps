FROM eclipse-temurin:21-jdk as builder

WORKDIR /app

# Download and build Entralinked
RUN git clone --recurse-submodules https://github.com/kuroppoi/entralinked.git . && \
    chmod +x gradlew && \
    ./gradlew dist --no-daemon

# Runtime stage
FROM eclipse-temurin:21-jre-alpine

WORKDIR /opt/entralinked

# Install required tools
RUN apk add --no-cache curl

# Copy JAR from builder
COPY --from=builder /app/build/libs/entralinked.jar .

# Create data directories
RUN mkdir -p /opt/entralinked/players /opt/entralinked/users

# Copy config (will be overridden by volume mount)
COPY config.json .

# Expose ports
EXPOSE 80 443 29900/udp 53/udp

# Run application
ENTRYPOINT ["java", "-Djava.awt.headless=true", "-Xmx1g", "-jar", "entralinked.jar", "disablegui"]
