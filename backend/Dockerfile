# Build stage
FROM golang:1.22-alpine AS builder
WORKDIR /app

RUN apk add --no-cache git ca-certificates tzdata

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build \
    -ldflags="-w -s -X main.version=$(git describe --tags --always 2>/dev/null || echo dev)" \
    -o /app/server ./cmd/server

# Production stage
FROM alpine:3.19
RUN apk add --no-cache ca-certificates tzdata curl

RUN addgroup -S -g 1000 appgroup && adduser -S -u 1000 -G appgroup appuser

COPY --from=builder /app/server /usr/local/bin/server

USER appuser

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8080/healthz || exit 1

CMD ["server"]