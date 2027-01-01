# opic-kv 后端镜像（基于 opic-techbase gopherforge 多阶段构建模式）
FROM golang:1.27-alpine AS builder
ENV GOPROXY=https://goproxy.cn,direct
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /out/opic-kv ./cmd/techbase

FROM alpine:3.20
ENV TZ=Asia/Shanghai
COPY --from=builder /etc/ssl/certs/ /etc/ssl/certs/
RUN adduser -D -u 10001 app
WORKDIR /app
COPY --from=builder /out/opic-kv ./opic-kv
COPY configs ./configs
COPY models ./models
COPY migrations ./migrations
COPY --from=builder /src/frontend/dist ./frontend/dist
USER app
EXPOSE 9680
ENTRYPOINT ["/app/opic-kv"]
