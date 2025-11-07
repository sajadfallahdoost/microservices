# Allow overriding the Go base image to work around registry outages
ARG GO_IMAGE=public.ecr.aws/docker/library/golang:1.22-alpine
FROM ${GO_IMAGE} AS builder
WORKDIR /src
ENV GOPROXY=https://goproxy.io,direct
COPY go.mod .
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /out/product ./cmd/server

FROM alpine:latest
RUN apk --no-cache add ca-certificates tzdata
WORKDIR /root/
COPY --from=builder /src/templates ./templates
COPY --from=builder /out/product ./product
EXPOSE 8080
CMD ["./product"]

