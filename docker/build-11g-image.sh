#!/usr/bin/env bash
# Builds the image oracle-db:11g-xe from Oracle's official build files.
# Usage: docker/build-11g-image.sh [path/to/oracle-xe-11.2.0-1.0.x86_64.rpm.zip]
set -euo pipefail

INSTALLER="${1:-oracle-xe-11.2.0-1.0.x86_64.rpm.zip}"
IMAGE="oracle-db:11g-xe"
# Oracle removed the 11.2.0.2 build files from the main branch (2026-10-20, "Remove Retired Versions").
# This is the last commit that still has them.
COMMIT="6a8129a1540baa292da85fb0cc94f9d402ffb53b"
WORK="$(cd "$(dirname "$0")" && pwd)/.oracle-docker-images"
DOCKERFILES="$WORK/OracleDatabase/SingleInstance/dockerfiles"

if [ ! -f "$INSTALLER" ]; then
  echo "Installer not found: $INSTALLER" >&2
  echo "Download 'Oracle Database 11g Release 2 Express Edition for Linux x64'" >&2
  echo "(oracle-xe-11.2.0-1.0.x86_64.rpm.zip, Oracle account needed) and pass its path." >&2
  exit 1
fi

if [ ! -d "$WORK/.git" ]; then
  git clone --filter=blob:none --no-checkout https://github.com/oracle/docker-images.git "$WORK"
fi
git -C "$WORK" fetch --quiet origin "$COMMIT" 2>/dev/null || true
git -C "$WORK" checkout --quiet "$COMMIT"

cp "$INSTALLER" "$DOCKERFILES/11.2.0.2/"
cd "$DOCKERFILES"
./buildContainerImage.sh -v 11.2.0.2 -t "$IMAGE" -x      # verifies the installer's MD5 itself

echo "Built $IMAGE. Start it with: docker compose --profile own-image up -d oracle11g-own"
