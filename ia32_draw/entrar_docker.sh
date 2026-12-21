#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "Construint (si cal) la imatge Docker IA-32 (esc2-ia32)..."
docker build --platform linux/386 -t esc2-ia32 "$SCRIPT_DIR"

echo "Entrant a l'entorn Linux IA-32 (32 bits i386)..."
echo "Carpeta muntada a /workspace (estas a /workspace/ia32_draw)"
docker run --rm -it --platform linux/386 \
    -v "$PROJECT_ROOT:/workspace" \
    -w /workspace/ia32_draw \
    esc2-ia32 bash
