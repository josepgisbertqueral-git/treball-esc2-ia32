# Construir i executar amb: --platform linux/386
FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc \
    g++ \
    gdb \
    binutils \
    make \
    libc6-dev \
    nano \
    less \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace/ia32_draw
