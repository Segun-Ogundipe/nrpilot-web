# ------------------------
# Builder Environment
# ------------------------
FROM node:24-alpine AS builder

WORKDIR /app

COPY package*.json /app

RUN --mount=type=cache,target=/root/.npm npm ci

COPY . /app

RUN npm run build

# ------------------------
# Runtime Environment
# ------------------------
FROM nginx:1.28.0-alpine

COPY nginx.conf /etc/nginx/nginx.conf

COPY --from=builder --chown=nginx:nginx /app/dist /usr/share/nginx/html

RUN chown -R nginx:nginx /var/cache/nginx

USER nginx

EXPOSE 80

ENTRYPOINT ["nginx", "-c", "/etc/nginx/nginx.conf"]
CMD ["-g", "daemon off;"]
