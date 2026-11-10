#!/usr/bin/env bash
# Updates Casks/jam-sql-studio.rb to a released Jam SQL Studio version.
#
# Usage: scripts/update-cask.sh <version>     e.g. scripts/update-cask.sh 1.5.11
#
# Downloads the Apple Silicon and Intel DMGs of that version from downloads.jamsql.com into a
# temporary directory, computes their SHA-256, writes `version` and both `sha256` values into the
# cask and prints the diff. It stops with an error if either DMG URL does not answer HTTP 200.
# It does not commit anything.
set -euo pipefail

if [ $# -ne 1 ] || ! [[ $1 =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "usage: $0 <version>   (for example: $0 1.5.10)" >&2
  exit 2
fi

version=$1
repo=$(cd "$(dirname "$0")/.." && pwd)
cask="$repo/Casks/jam-sql-studio.rb"
base_url="https://downloads.jamsql.com/downloads"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d ' ' -f 1
  else
    shasum -a 256 "$1" | cut -d ' ' -f 1
  fi
}

# Check both URLs before downloading anything.
for arch in arm64 x64; do
  url="$base_url/JamSQLStudio-$version-mac-$arch.dmg"
  status=$(curl -sS -o /dev/null -w '%{http_code}' --head "$url") || status="no response"
  if [ "$status" != "200" ]; then
    echo "error: $url answered HTTP $status, expected 200" >&2
    exit 1
  fi
done

for arch in arm64 x64; do
  url="$base_url/JamSQLStudio-$version-mac-$arch.dmg"
  echo "Downloading $url"
  curl -fsS --retry 3 -o "$tmp/$arch.dmg" "$url"
  # A DMG ends with a 512-byte "koly" trailer; anything else is not the installer.
  if [ "$(tail -c 512 "$tmp/$arch.dmg" | head -c 4)" != "koly" ]; then
    echo "error: $url did not return a DMG" >&2
    exit 1
  fi
done

sha_arm=$(sha256_of "$tmp/arm64.dmg")
sha_intel=$(sha256_of "$tmp/x64.dmg")

cp "$cask" "$tmp/before.rb"
awk -v version="$version" -v sha_arm="$sha_arm" -v sha_intel="$sha_intel" '
  /^  version "[^"]*"$/ { sub(/"[^"]*"/, "\"" version "\""); n++ }
  /^  sha256 arm: +"[0-9a-f]+",$/ { sub(/"[0-9a-f]+"/, "\"" sha_arm "\""); n++ }
  /^         intel: "[0-9a-f]+"$/ { sub(/"[0-9a-f]+"/, "\"" sha_intel "\""); n++ }
  { print }
  END { if (n != 3) { print "error: expected 3 lines to update in the cask, found " n > "/dev/stderr"; exit 1 } }
' "$tmp/before.rb" > "$tmp/after.rb"
cp "$tmp/after.rb" "$cask"

echo
echo "version $version"
echo "  arm64: $sha_arm"
echo "  x64:   $sha_intel"
echo
if diff -u "$tmp/before.rb" "$cask" | sed -e "1s|.*|--- a/Casks/jam-sql-studio.rb|" -e "2s|.*|+++ b/Casks/jam-sql-studio.rb|"; then
  echo "No change: the cask already has version $version with these hashes."
fi
