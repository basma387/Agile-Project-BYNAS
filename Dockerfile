FROM ghcr.io/cirruslabs/flutter:3.44.0 AS builder

# Upgrade Flutter to a version with Dart >= 3.13.0
RUN git -C /sdks/flutter fetch --tags && git -C /sdks/flutter checkout 3.47.8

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

# Copy Nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
