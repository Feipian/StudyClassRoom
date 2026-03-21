# Build stage
FROM golang:1.25-alpine AS builder

WORKDIR /app

# Copy go mod files
COPY go.mod go.sum ./

# Download dependencies
RUN go mod download

RUN go mod tidy

# Copy source code
COPY . .

# 4. Run tidy to make sure everything is clean
RUN go mod tidy

# Build the application
RUN CGO_ENABLED=0 GOOS=linux go build -o classroom-server ./cmd/server/main.go

# Verify binary was created
RUN ls -la /app/classroom-server

# Runtime stage
FROM alpine:latest

WORKDIR /app

# Install ca-certificates for HTTPS
RUN apk --no-cache add ca-certificates

# Copy the binary from builder
COPY --from=builder /app/classroom-server .

# Verify binary was copied
RUN ls -la /app/classroom-server

# Copy .env file
COPY .env .

# Expose port
EXPOSE 8080

# Set environment variables (these can be overridden)
ENV PORT=8080
ENV DB_PATH=/app/cmd/server/classroom.db
ENV JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars

# Run the application
CMD ["/bin/sh", "-c", "/app/classroom-server"]
