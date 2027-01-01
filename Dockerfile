# opic-kv 运行时镜像（二进制在 CI/本机预编译，alpine 只放运行时）
FROM alpine:3.20
ENV TZ=Asia/Shanghai
COPY --from=alpine:3.20 /etc/ssl/certs/ /etc/ssl/certs/
RUN adduser -D -u 10001 app
WORKDIR /app
COPY opic-kv ./opic-kv
COPY configs ./configs
COPY models ./models
COPY migrations ./migrations
COPY frontend/dist ./frontend/dist
RUN chmod +x ./opic-kv
USER app
EXPOSE 9680
ENTRYPOINT ["/app/opic-kv"]
