# =============================================================================
# Stage 1: build — compila la SPA React con Vite
# =============================================================================
FROM node:20-alpine AS builder

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts \
    && npm cache clean --force

COPY . .

ARG VITE_API_DESPACHOS_URL=http://localhost:8081
ARG VITE_API_VENTAS_URL=http://localhost:8080
ENV VITE_API_DESPACHOS_URL=${VITE_API_DESPACHOS_URL}
ENV VITE_API_VENTAS_URL=${VITE_API_VENTAS_URL}

RUN npm run build \
    && rm -rf node_modules

# =============================================================================
# Stage 2: runtime — sirve archivos estáticos con Nginx (usuario no root)
# =============================================================================
FROM nginxinc/nginx-unprivileged:1.27-alpine AS runtime

USER root
RUN apk del --purge apk-tools 2>/dev/null || true \
    && rm -rf /var/cache/apk/* /tmp/*
USER nginx

COPY --from=builder --chown=nginx:nginx /app/dist /usr/share/nginx/html
COPY --chown=nginx:nginx nginx.conf /etc/nginx/conf.d/default.conf

ENV NGINX_ENVSUBST_OUTPUT_DIR=/etc/nginx/conf.d

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://127.0.0.1:8080/health || exit 1

CMD ["nginx", "-g", "daemon off;"]
