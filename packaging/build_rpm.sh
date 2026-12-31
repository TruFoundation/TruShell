#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <path-to-release-binary> [out-dir]"
  exit 1
fi

BINARY_PATH="$1"
OUT_DIR="${2:-dist}"

mkdir -p "$OUT_DIR"

if [ ! -f "$BINARY_PATH" ]; then
  echo "Binary not found: $BINARY_PATH"
  exit 2
fi

VERSION="$(sh "$(dirname "$0")/version.sh")"

# Ensure binary is executable
chmod +x "$BINARY_PATH" || true

# "src=dest" so the binary lands at /usr/local/bin/trushell. Passing the
# bare path with --prefix would install it at
# /usr/local/bin/src/trushell, which is not on anyone's PATH.
fpm -s dir -t rpm -n trushell -v "$VERSION" --depends bash --depends procps-ng --prefix /usr/local/bin "$BINARY_PATH=trushell" -p "$OUT_DIR/trushell_${VERSION}_x86_64.rpm"

echo "RPM created in $OUT_DIR"
