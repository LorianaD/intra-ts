# ==============================
# Stage 1 - Build TypeScript
# ==============================

FROM node:24-alpine AS build

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

RUN npm run build


# ==============================
# Stage 2 - Nginx
# ==============================

FROM nginx:alpine AS runtime

COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY --from=build /app/index.html /usr/share/nginx/html/index.html

COPY --from=build /app/dist /usr/share/nginx/html/dist

COPY --from=build /app/src /usr/share/nginx/html/src

COPY --from=build /app/public /usr/share/nginx/html/public

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
