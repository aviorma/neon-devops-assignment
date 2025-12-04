# Build stage
FROM golang:1.21-alpine AS builder

WORKDIR /app

# Copy go mod files
COPY go.mod ./

# Copy source code
COPY main.go ./

# Build binary
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o hello-devops .

# Production stage
FROM alpine:3.23

RUN apk --no-cache add ca-certificates

WORKDIR /app

# Copy binary from builder
COPY --from=builder /app/hello-devops .

# Use non-root user
RUN adduser -D -u 1000 appuser
USER appuser

# Expose non-privileged port
EXPOSE 8080

CMD ["./hello-devops"]
