
# Checkout Service - Custom DevOps container configuration
# Application source: Google Online Boutique (Apache 2.0)

# Stage 1: Build application
FROM golang:1.27.5-alpine AS builder

WORKDIR /build

COPY go.mod go.sum ./

RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build \
    -ldflags="-s -w" \
    -o /checkoutservice .

# Stage 2: Production runtime
FROM gcr.io/distroless/static-debian12:nonroot AS runtime

WORKDIR /app

COPY --from=builder /checkoutservice /app/checkoutservice

ENV PORT=5050 \
    GOTRACEBACK=single

USER 65532:65532

EXPOSE 5050

ENTRYPOINT ["/app/checkoutservice"]
