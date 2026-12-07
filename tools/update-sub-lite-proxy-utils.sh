#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
destination="$root/sub-lite/proxy-utils.esm.mjs"
repo='sub-store-org/Sub-Store'

stage=$(mktemp -d "$root/sub-lite/.proxy-utils.XXXXXX")
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM

download() {
  curl -q -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 10 --max-time 120 "$@"
}

download -o "$stage/release.json" "https://api.github.com/repos/$repo/releases/latest"
asset=$(jq -ec --arg prefix "https://github.com/$repo/releases/download/" '
  [.assets[] | select(.name == "proxy-utils.esm.mjs" and
    (.browser_download_url | startswith($prefix)) and
    (.digest | strings | test("^sha256:[0-9a-f]{64}$")))] |
  if length == 1 then .[0] else error("Expected one proxy-utils.esm.mjs asset with a SHA-256 digest") end
' "$stage/release.json")
url=$(printf '%s\n' "$asset" | jq -er '.browser_download_url')
digest=$(printf '%s\n' "$asset" | jq -er '.digest | sub("^sha256:"; "")')
version=$(jq -er '.tag_name' "$stage/release.json")

download -o "$stage/proxy-utils.esm.mjs" "$url"
printf '%s  %s\n' "$digest" "$stage/proxy-utils.esm.mjs" | sha256sum -c -
mv -f "$stage/proxy-utils.esm.mjs" "$destination"
printf 'Updated Sub-Lite proxy-utils.esm.mjs from Sub-Store %s.\n' "$version"
