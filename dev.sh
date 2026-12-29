#!/bin/sh
# Runs the containerised Blood compiler against this checkout, e.g. ./dev.sh check, ./dev.sh test vein
set -e
cd "$(dirname "$0")"
docker build -q --target toolchain -t vein-toolchain . >/dev/null
exec docker run --rm -v "$PWD":/app -v vein-blood-cache:/root/.cache/blood -w /app vein-toolchain blood "$@"
