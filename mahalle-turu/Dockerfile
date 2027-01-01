FROM node:24-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts
COPY index.html gizlilik.html style.css server.mjs ./
COPY js js
COPY vendor vendor
ENV PORT=8080 ONBELLEK=/tmp/karo
USER node
EXPOSE 8080
CMD ["node", "server.mjs"]
