FROM golang:alpine AS builder

RUN apk add --no-cache git ca-certificates

WORKDIR /src
COPY silo-main/ .

ENV GOPROXY=https://goproxy.cn,direct
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/silo .

# Этап 2: Финальный образ на Alpine
FROM alpine:3.21

RUN apk add --no-cache ca-certificates tzdata curl

COPY --from=builder /out/silo /usr/local/bin/silo
RUN chmod +x /usr/local/bin/silo

ENV TZ=Asia/Yekaterinburg

EXPOSE 9000 9001
VOLUME ["/data"]

ENTRYPOINT ["silo"]
CMD ["server", "/data", "--console-address", ":9001"]