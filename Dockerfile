# ==================================
# Stage 1: Frontend Build
# ==================================
FROM node:22-alpine AS frontend-builder

WORKDIR /app/client

COPY client/package*.json ./
RUN npm ci

COPY client/ .
RUN npm run build


# ==================================
# Stage 2: Backend Build
# ==================================
FROM node:22-alpine AS backend-builder

WORKDIR /app/server

# Copy Prisma files before installing dependencies
COPY server/prisma ./prisma
COPY server/prisma.config.ts ./

# Copy package files
COPY server/package*.json ./

# Prisma generate needs a URL in the config,
# but does not connect to the database.
ENV DIRECT_URL="postgresql://placeholder:placeholder@localhost:5432/placeholder"

# Install dependencies
# postinstall can now find the Prisma schema
RUN npm ci

# Copy remaining backend files
COPY server/ .

# Generate Prisma Client
RUN npx prisma generate

# Build TypeScript
RUN npm run build

# Remove development dependencies
RUN npm prune --omit=dev


# ==================================
# Stage 3: Production
# ==================================
FROM node:22-alpine AS production

WORKDIR /app/server

ENV NODE_ENV=production

COPY --from=backend-builder /app/server/node_modules ./node_modules
COPY --from=backend-builder /app/server/dist ./dist
COPY --from=backend-builder /app/server/package.json ./package.json

COPY --from=backend-builder /app/server/prisma ./prisma
COPY --from=backend-builder /app/server/prisma.config.ts ./prisma.config.ts

COPY --from=backend-builder /app/server/src/generated ./src/generated

COPY --from=backend-builder /app/server/certs ./certs

COPY --from=frontend-builder /app/client/dist ./client/dist

EXPOSE 4000

CMD ["npm", "start"]