FROM node:22-alpine
WORKDIR /app
COPY src ./src
RUN rm -rf /usr/local/lib/node_modules/npm
USER node
EXPOSE 3000
CMD ["node", "src/server.js"]
