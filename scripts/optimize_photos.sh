#!/bin/sh
# Resize every photo to max 1200px long edge and recompress as JPEG quality 78.
# Usage: sh scripts/optimize_photos.sh [dir]
set -e
DIR="${1:-photos}"
sips -Z 1200 -s formatOptions 78 "$DIR"/*.jpg >/dev/null
du -sh "$DIR"
