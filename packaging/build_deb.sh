#!/usr/bin/env bash
# Makes dist/trushell_<version>_<arch>.deb from a built trushell.
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <path-to-trushell> [out-dir]"
  exit 1
fi

binary="$1"
out="${2:-dist}"
top="$(cd "$(dirname "$0")/.." && pwd)"
version="$(sh "$top/packaging/version.sh")"
arch="$(dpkg --print-architecture)"
root="$(mktemp -d)"
trap 'rm -r "$root"' EXIT

chmod 755 "$root"
install -D -m 755 "$binary" "$root/usr/bin/trushell"
install -D -m 644 "$top/README.md" "$root/usr/share/doc/trushell/README.md"
install -D -m 644 "$top/LICENSE.md" "$root/usr/share/doc/trushell/copyright"
mkdir -p "$root/DEBIAN" "$out"
cat > "$root/DEBIAN/control" <<CONTROL
Package: trushell
Version: $version
Architecture: $arch
Maintainer: TruFoundation
Section: shells
Priority: optional
Depends: libc6, bash, procps
Recommends: git
Homepage: https://github.com/TruFoundation/TruShell
Description: Experimental shell for people and AI agents
 A shell with a small typed language and sandboxed plugins, and a terminal
 that AI agents can use from the command line or over MCP. Alpha.
CONTROL
dpkg-deb --root-owner-group --build "$root" "$out/trushell_${version}_${arch}.deb"
