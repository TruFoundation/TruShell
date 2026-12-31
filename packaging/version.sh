#!/bin/sh
# The version in src/commands.rv, the one place it's written.
sed -n 's/^let VERSION = "\([0-9.]*\)"$/\1/p' "$(dirname "$0")/../src/commands.rv"
