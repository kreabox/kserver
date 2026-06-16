FROM golang:1.22-alpine
RUN apk add --no-cache git bash curl build-base
# Install Air for hot-reloading
RUN go install github.com/cosmtrek/air@latest
WORKDIR /var/www/html
