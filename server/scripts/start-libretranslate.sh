#!/bin/sh
# Starts a local LibreTranslate instance with English and Russian models.
# The first run downloads the models (a few hundred megabytes) and needs internet.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SERVER_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
VENV="$SERVER_DIR/.libretranslate-venv"
HOST="${LIBRETRANSLATE_HOST:-127.0.0.1}"
PORT="${LIBRETRANSLATE_PORT:-5001}"

if [ ! -x "$VENV/bin/libretranslate" ]; then
  echo "Creating the LibreTranslate virtual environment in $VENV ..."
  python3 -m venv "$VENV"
  "$VENV/bin/pip" install --quiet --upgrade pip
  "$VENV/bin/pip" install "libretranslate>=1.9,<2"
fi

echo "LibreTranslate: http://$HOST:$PORT"
exec "$VENV/bin/libretranslate" \
  --host "$HOST" \
  --port "$PORT" \
  --load-only en,ru
