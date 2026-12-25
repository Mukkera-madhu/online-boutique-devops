
# Frontend - Custom DevOps container configuration
# Application source: Google Online Boutique (Apache 2.0)

# Stage 1: Build application
FROM golang:1.27.5-alpine AS builder

WORKDIR /build

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build \
    -ldflags="-s -w" \
    -o /frontend .

# Stage 2: Production runtime
FROM gcr.io/distroless/static-debian12:nonroot AS runtime

WORKDIR /app

COPY --from=builder /frontend /app/server
COPY --from=builder /build/templates /app/templates
COPY --from=builder /build/static /app/static

ENV PORT=8080 \
    GOTRACEBACK=single

USER 65532:65532

EXPOSE 8080

ENTRYPOINT ["/app/server"]
