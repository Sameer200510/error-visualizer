# Base image with Node.js
FROM node:18-bullseye

# Install system dependencies for the C compiler
RUN apt-get update && apt-get install -y \
    build-essential \
    flex \
    bison \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy the whole project
COPY . .

# Build the C compiler (Linux version)
RUN chmod +x build.sh && ./build.sh

# Move into web-ui to set up the server
WORKDIR /app/web-ui

# Install Node dependencies
RUN npm install

# Expose port 3000
EXPOSE 3000

# Run the server
CMD ["node", "server.js"]
