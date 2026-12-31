
# Ad Service - Custom DevOps container configuration
# Application source: Google Online Boutique (Apache 2.0)

# Stage 1: Build application
FROM eclipse-temurin:25.0.5.1_2-jdk-noble AS builder

WORKDIR /app

COPY build.gradle settings.gradle gradlew ./
COPY gradle ./gradle

RUN chmod +x gradlew

RUN ./gradlew --no-daemon downloadRepos

COPY . .

RUN chmod +x gradlew && \
    ./gradlew --no-daemon installDist

# Stage 2: Production runtime
FROM eclipse-temurin:25.0.5.1_2-jre-alpine AS runtime

RUN apk upgrade --no-cache

RUN addgroup -S appgroup && \
    adduser -S appuser -G appgroup

WORKDIR /app

COPY --from=builder --chown=appuser:appgroup \
    /app/build/install/hipstershop/ ./

ENV JAVA_OPTS="-XX:MaxRAMPercentage=75.0"

USER appuser

EXPOSE 9555

ENTRYPOINT ["/app/bin/AdService"]
