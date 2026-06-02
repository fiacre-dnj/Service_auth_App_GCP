# --- Build stage ---
FROM node:22-alpine AS build
WORKDIR /app

# Installer toutes les dépendances (dev incluses) pour compiler
COPY package*.json ./
RUN npm ci

# Compiler le projet NestJS vers dist/
COPY . .
RUN npm run build

# Élaguer les devDependencies : il ne reste que le runtime de production
RUN npm prune --omit=dev

# --- Runtime stage ---
FROM node:22-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production

# Tourner en utilisateur non-root (déjà présent dans l'image node)
USER node

COPY --chown=node:node --from=build /app/node_modules ./node_modules
COPY --chown=node:node --from=build /app/dist ./dist
COPY --chown=node:node --from=build /app/package.json ./package.json

# service-auth écoute sur le port 3001
EXPOSE 3001
CMD ["node", "dist/main"]
