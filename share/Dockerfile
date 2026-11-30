# BladeWatch share server: the Angular pages are built first, then embedded in one static Go
# binary on a distroless base, running as a non-root user.
FROM node:24 AS web
WORKDIR /web
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web/ ./
RUN npx ng build

FROM golang:1.26 AS server
WORKDIR /src
COPY server/go.mod server/go.sum ./
RUN go mod download
COPY server/ ./
COPY --from=web /web/dist/share-web/browser/ ./web/dist/
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/share-server ./cmd/share-server \
 && mkdir -p /out/data

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=server /out/share-server /share-server
# The named volume is created from this directory, so it is writable by the nonroot user.
COPY --from=server --chown=65532:65532 /out/data /data
ENV DB_PATH=/data/share.db
EXPOSE 8080 8081
USER 65532:65532
ENTRYPOINT ["/share-server"]
