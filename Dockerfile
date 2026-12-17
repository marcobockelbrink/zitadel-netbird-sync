# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

# Both base images are Chainguard images, pinned by digest; Renovate keeps them
# current. Pulling them needs a login to cgr.dev (see the workflows).
# The -dev variant brings the shell that RUN needs.
FROM --platform=$BUILDPLATFORM cgr.dev/bwi.de/go:1.27-dev@sha256:bb36f9fcad90e6a6c58d5a58e5f1f5eed8176dc40597c94ad3654736915efa36 AS build
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
    go build -trimpath -ldflags="-s -w" -o /out/zitadel-netbird-sync .

# No shell, no package manager, runs as an unprivileged user.
FROM cgr.dev/bwi.de/static:latest@sha256:e5482b767cf0456f583900d3a8162bb2f7fd60fa65b0a36f904262dfefabbfae
COPY --from=build /out/zitadel-netbird-sync /zitadel-netbird-sync
USER 65532:65532
ENTRYPOINT ["/zitadel-netbird-sync"]
