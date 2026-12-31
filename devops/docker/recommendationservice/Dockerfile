
# Recommendation Service - Custom DevOps container configuration
# Application source: Google Online Boutique (Apache 2.0)

# Stage 1: Build dependencies
FROM python:3.15.3-alpine AS builder

WORKDIR /build

RUN apk add --no-cache g++ linux-headers

COPY requirements.txt .

RUN python -m venv /opt/venv

RUN /opt/venv/bin/pip install --no-cache-dir -r requirements.txt

# Stage 2: Runtime environment
FROM python:3.15.3-alpine AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH" \
    PORT=8080

RUN apk upgrade --no-cache && apk add --no-cache libstdc++

RUN addgroup -S appgroup && \
    adduser -S appuser -G appgroup

WORKDIR /recommendationservice

COPY --from=builder /opt/venv /opt/venv

COPY --chown=appuser:appgroup . .

USER appuser

EXPOSE 8080

CMD ["python", "recommendation_server.py"]

