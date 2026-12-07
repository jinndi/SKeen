#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
source="$root/sub-store/templates"
destination="$root/sub-lite/templates"

[ -d "$source" ] || { printf 'Templates directory not found: %s\n' "$source" >&2; exit 1; }
stage=$(mktemp -d "$root/sub-lite/.templates.XXXXXX")
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM

# Verify the copy completes before removing the previous templates.
cp -R "$source" "$stage/templates"
rm -rf "$destination"
mv "$stage/templates" "$destination"
printf 'Synced sub-lite/templates from sub-store/templates.\n'
