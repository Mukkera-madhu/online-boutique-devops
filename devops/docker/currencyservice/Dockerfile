
# Currency Service - Custom DevOps container configuration
# Application source: Google Online Boutique (Apache 2.0)

# Stage 1: Build dependencies
FROM node:26.15.0-alpine AS builder

WORKDIR /usr/src/app

RUN apk add --no-cache python3 make g++

COPY package.json package-lock.json ./

RUN npm ci --omit=dev

# Stage 2: Production runtime
FROM node:26.15.0-alpine AS runtime


RUN apk upgrade --no-cache && \
    rm -rf /usr/local/lib/node_modules/npm && \
    rm -f /usr/local/bin/npm /usr/local/bin/npx

ENV NODE_ENV=production \
    PORT=7000

WORKDIR /usr/src/app

COPY --from=builder --chown=node:node /usr/src/app/node_modules ./node_modules

COPY --chown=node:node . .

USER node

RUN node -e "require('@google-cloud/profiler')"

EXPOSE 7000

ENTRYPOINT ["node", "server.js"]
