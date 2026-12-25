
# Product Catalog Service - Custom DevOps container configuration
# Application source: Google Online Boutique (Apache 2.0)

# Stage 1: Build environment
FROM golang:1.27.5-alpine AS builder

WORKDIR /build

# Download dependencies
COPY go.mod go.sum ./

RUN go mod download

# Copy application source
COPY . .

# Compile application
RUN CGO_ENABLED=0 GOOS=linux go build \
    -ldflags="-s -w" \
    -o /productcatalogservice .

# Stage 2: Runtime environment
FROM gcr.io/distroless/static-debian12:nonroot AS runtime

WORKDIR /app

# Copy compiled executable
COPY --from=builder /productcatalogservice /app/server

# Copy product data
COPY --from=builder /build/products.json /app/products.json

ENV PORT=3550 \
    GOTRACEBACK=single

USER 65532:65532

EXPOSE 3550

ENTRYPOINT ["/app/server"]
