
# Cart Service - Custom DevOps container configuration
# Application source: Google Online Boutique (Apache 2.0)

# Stage 1: Build application
FROM mcr.microsoft.com/dotnet/sdk:10.0.404-noble AS builder

WORKDIR /build

COPY cartservice.csproj ./

RUN dotnet restore cartservice.csproj

COPY . .

RUN dotnet publish cartservice.csproj \
    -c Release \
    --self-contained true \
    -p:PublishSingleFile=true \
    -p:PublishTrimmed=true \
    -p:TrimMode=full \
    -o /cartservice

# Stage 2: Production runtime
FROM mcr.microsoft.com/dotnet/runtime-deps:10.0.15-noble-chiseled AS runtime

WORKDIR /app

COPY --from=builder /cartservice/ ./

ENV DOTNET_EnableDiagnostics=0 \
    ASPNETCORE_HTTP_PORTS=7070 \
    ASPNETCORE_ENVIRONMENT=Production

USER 1000:1000

EXPOSE 7070

ENTRYPOINT ["/app/cartservice"]
