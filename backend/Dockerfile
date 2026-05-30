FROM golang:alpine as builder
WORKDIR /app
COPY ["main.go", "go.mod", "go.sum", "./"]
COPY docs/ docs/
COPY pkg/ pkg/
RUN go build -o server

FROM alpine
COPY --from=builder /app/server /
ENTRYPOINT ["/server"]
