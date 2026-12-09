# ---------- Stage 1: build the React frontend ----------
FROM node:20-alpine AS frontend-build
WORKDIR /app
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
# Same-origin API paths: nginx routes /api/* to the right service
ENV VITE_API_BASE_URL=/api
ENV VITE_AUTH_BASE_URL=/api
RUN npm run build

# ---------- Stage 2: one runtime image (nginx + backend + auth) ----------
FROM node:20-alpine
RUN apk add --no-cache nginx gettext
WORKDIR /app

COPY auth-service/package*.json ./auth/
RUN cd auth && npm ci --omit=dev
COPY auth-service/ ./auth/

COPY backend/package*.json ./backend/
RUN cd backend && npm ci --omit=dev
COPY backend/ ./backend/

COPY --from=frontend-build /app/dist /usr/share/nginx/html
COPY deploy/nginx.conf.template /etc/nginx/nginx.conf.template
COPY deploy/start.sh /start.sh
RUN chmod +x /start.sh

ENV NODE_ENV=production
EXPOSE 10000
CMD ["/start.sh"]
