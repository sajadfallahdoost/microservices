FROM node:20-alpine
WORKDIR /app

# Copy package files
COPY package.json package-lock.json* ./

# Install dependencies
RUN npm ci || npm install

# Copy source code
COPY . .

# Compile TypeScript
RUN npm run build || npx tsc

# Expose port
EXPOSE 8070

# Start the application
CMD ["node", "dist/index.js"]

