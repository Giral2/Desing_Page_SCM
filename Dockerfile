# Etapa "base": Node fijo (misma versión que el desarrollo) + dependencias.
# Se copian primero solo los package*.json para que Docker reutilice esta capa
# mientras las dependencias no cambien.
FROM node:24-alpine AS base
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

# Etapa "dev": servidor de desarrollo con recarga en vivo (lo usa compose.yaml).
FROM base AS dev
EXPOSE 4321
CMD ["npm", "run", "dev", "--", "--host", "0.0.0.0"]

# Etapa "build": genera la página estática en /app/dist.
FROM base AS build
COPY . .
RUN npm run build

# Etapa final "runtime": solo nginx + el resultado. Sin Node ni node_modules.
FROM nginx:alpine AS runtime
COPY nginx/nginx.conf /etc/nginx/nginx.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
