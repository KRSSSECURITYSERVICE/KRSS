FROM node:20-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY package*.json ./
COPY . .
RUN mkdir -p /app/private/uploads && chown -R node:node /app
USER node
EXPOSE 3000
CMD ["npm", "start"]
