# Allow overriding the Go base image to work around registry outages
ARG GO_IMAGE=golang:1.22-alpine
FROM ${GO_IMAGE} AS builder
WORKDIR /src
COPY go.mod .
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /out/analytics ./cmd/server

FROM scratch
COPY --from=builder /out/analytics /analytics
EXPOSE 8082
ENTRYPOINT ["/analytics"]

