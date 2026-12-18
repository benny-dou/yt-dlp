# Docker yt-dlp

This repo packages the official [yt-dlp](https://github.com/yt-dlp/yt-dlp) Linux amd64 standalone binary (`yt-dlp_linux`, PyInstaller build, glibc 2.17+) into a minimal container image and publishes it from CI.

## Layout

```text
Dockerfile                   downloads + verifies yt-dlp_linux, copies it into debian:forky-slim
.github/workflows/daily.yml  daily upstream release check + image build (below)
```

## Daily build

`.github/workflows/daily.yml` (cron 08:00 UTC, plus manual dispatch):

1. Resolve the latest stable release tag from `yt-dlp/yt-dlp` (`releases/latest`).
2. Skip when both `ghcr.io/benny-dou/yt-dlp:<tag>` and `:latest` exist and point to the same digest.
3. Build the linux/amd64 image: the Dockerfile downloads `yt-dlp_linux` and `SHA2-256SUMS` for the release tag, verifies the SHA-256 checksum, and copies the binary into `debian:forky-slim`. The image contains only the yt-dlp binary (plus the base runtime; CA certificates come from the bundled certifi).
4. Smoke-test the image (`yt-dlp --version` must equal the release tag, `--help` must succeed).
5. Publish `ghcr.io/benny-dou/yt-dlp:<tag>` and `ghcr.io/benny-dou/yt-dlp:latest`.

No GitHub releases are published, and pushes to this repo do not trigger builds (cron + manual dispatch only).

## Usage

Copy the binary into another image (pin the tag or digest):

```dockerfile
FROM ghcr.io/benny-dou/yt-dlp:latest@sha256:... AS yt-dlp
COPY --from=yt-dlp /usr/local/bin/yt-dlp /usr/local/bin/
```

YouTube extraction also needs a JavaScript runtime for YouTube's `n`/`sig` challenges. This image intentionally does not bundle one; install Deno separately (e.g. copy `/usr/bin/deno` from `ghcr.io/denoland/deno`).
