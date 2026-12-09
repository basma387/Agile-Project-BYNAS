# Stage 1: Build the Flutter web app
FROM ghcr.io/cirruslabs/flutter:3.44.0 AS builder
WORKDIR /app

# Copy pubspec files first for dependency caching
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# Copy the rest of the source code
COPY . .

# Build the web app in release mode
RUN flutter build web --release

# Stage 2: Serve with Nginx
FROM nginx:alpine

# Remove default Nginx page
RUN rm -rf /usr/share/nginx/html/*

# Copy built web assets
COPY --from=builder /app/build/web /usr/share/nginx/html

# Copy Nginx config (see below)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Render uses the PORT environment variable
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
