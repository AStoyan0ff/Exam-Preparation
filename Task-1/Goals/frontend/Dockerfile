FROM node:22-bookworm-slim

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY public ./public
COPY src ./src

ENV HOST=0.0.0.0

EXPOSE 3000

CMD ["npm", "start"]
