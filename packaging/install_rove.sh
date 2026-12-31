#!/bin/sh
# Installs the version of Rove that TruShell is built with, for CI and for
# anyone building it. To move to a newer Rove, change the number here, run
# `rove check` and `rove test`, and commit that together.
set -eu
version="0.6.0"
ROVE_INSTALL_FROM="https://github.com/rove-language/rove/releases/download/v$version"
# When a download fails, Rove's installer builds the newest code instead.
# That wouldn't be this version, so there is nothing for it to build from.
ROVE_SOURCE=/nowhere
export ROVE_INSTALL_FROM ROVE_SOURCE
script=$(mktemp)
curl -fsSL "https://raw.githubusercontent.com/rove-language/rove/v$version/install.sh" -o "$script"
sh "$script"
rm -f "$script"
# Later steps of a GitHub workflow find it too.
if [ -n "${GITHUB_PATH:-}" ]; then echo "${ROVE_HOME:-$HOME/.rove}/bin" >> "$GITHUB_PATH"; fi
