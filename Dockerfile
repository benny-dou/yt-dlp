# Minimal linux/amd64 image carrying only the official yt-dlp standalone Linux
# binary (yt-dlp_linux, PyInstaller build, glibc 2.17+).
#
# YTDLP_VERSION is the upstream release tag (e.g. 2026.12.12). The build
# downloads yt-dlp_linux and SHA2-256SUMS from that release, verifies the
# checksum, and copies the binary into a slim Debian runtime.
#
# YouTube JS challenge solving still requires a JavaScript runtime (Deno) in
# the consumer image; this image intentionally does not bundle one.

ARG YTDLP_VERSION=2026.12.12

FROM debian:forky-slim AS fetch
ARG YTDLP_VERSION
ARG RELEASE_URL=https://github.com/yt-dlp/yt-dlp/releases/download

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN set -eux \
    && curl -fsSL --proto '=https' --proto-redir '=https' \
        -o yt-dlp_linux "${RELEASE_URL}/${YTDLP_VERSION}/yt-dlp_linux" \
    && curl -fsSL --proto '=https' --proto-redir '=https' \
        -o SHA2-256SUMS "${RELEASE_URL}/${YTDLP_VERSION}/SHA2-256SUMS" \
    && grep '  yt-dlp_linux$' SHA2-256SUMS > yt-dlp_linux.sha256 \
    && sha256sum -c yt-dlp_linux.sha256 \
    && install -m 0755 yt-dlp_linux /usr/local/bin/yt-dlp \
    && /usr/local/bin/yt-dlp --version

FROM debian:forky-slim
ARG YTDLP_VERSION
LABEL org.opencontainers.image.title="yt-dlp" \
      org.opencontainers.image.version="${YTDLP_VERSION}"

# yt-dlp_linux is a PyInstaller binary that only needs glibc/libz/libdl/libpthread
# (present in Debian slim); its bundled certifi provides CA certificates.
COPY --from=fetch /usr/local/bin/yt-dlp /usr/local/bin/yt-dlp

ENTRYPOINT ["/usr/local/bin/yt-dlp"]
