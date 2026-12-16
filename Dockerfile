# One image from one commit: nginx serving the built admin panel. node never reaches the final image.

FROM node:22-alpine AS assets
LABEL project=missfitness-admin
WORKDIR /build
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY index.html vite.config.js jsconfig.json ./
COPY src src
# The API address is written in the source of this branch.
RUN npm run build

FROM nginx:1.30-alpine AS web
LABEL project=missfitness-admin
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=assets /build/dist /usr/share/nginx/html
