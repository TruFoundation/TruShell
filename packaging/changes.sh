#!/bin/sh
# What CHANGELOG.md says about one version: the text of its release.
set -eu
words="$(awk -v v="## $1" '$0 == v {on = 1; next} /^## / {on = 0} on' "$(dirname "$0")/../CHANGELOG.md")"
if [ -z "$words" ]; then
    echo "CHANGELOG.md has nothing under \"## $1\"" >&2
    exit 1
fi
printf '%s\n' "$words"
