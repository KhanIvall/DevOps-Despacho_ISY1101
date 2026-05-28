# =============================================================================
# Stage 1: build — compila el JAR con Maven
# =============================================================================
FROM maven:3.9.9-eclipse-temurin-17-alpine AS builder

WORKDIR /build

COPY pom.xml .
RUN mvn -B -q dependency:go-offline -DskipTests

COPY src ./src
RUN mvn -B -q package -DskipTests \
    && rm -rf /root/.m2/repository

# =============================================================================
# Stage 2: runtime — ejecuta la API con usuario no privilegiado
# =============================================================================
FROM eclipse-temurin:17-jre-alpine AS runtime

RUN addgroup -g 1001 -S appgroup \
    && adduser -u 1001 -S appuser -G appgroup \
    && apk del --purge apk-tools 2>/dev/null || true \
    && rm -rf /var/cache/apk/* /tmp/*

WORKDIR /app

COPY --from=builder --chown=appuser:appgroup /build/target/*.jar app.jar

USER appuser

EXPOSE 8081

ENV SERVER_PORT=8081 \
    SPRING_PROFILES_ACTIVE=default

ENV DB_ENDPOINT=localhost \
    DB_PORT=3306 \
    DB_NAME=despacho_db \
    DB_USERNAME=root \
    DB_PASSWORD=changeme

ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]
