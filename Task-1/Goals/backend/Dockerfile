FROM node:22-bookworm-slim

WORKDIR /app

COPY package.json ./
RUN npm install --omit=dev && mkdir -p logs

COPY app.js ./
COPY models ./models

EXPOSE 80

CMD ["node", "app.js"]
