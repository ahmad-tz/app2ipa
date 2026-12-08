#!/bin/bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 /Applications/MyApp.app" >&2
  exit 1
fi

output_dir="$PWD"
app="${1%/}"
if [[ ! -d "$app" || "$app" != *.app ]]; then
  echo "Error: provide a valid .app directory." >&2
  exit 1
fi
app="$(cd "$app" && pwd -P)"

# Prefer the actual iOS bundle inside the macOS wrapper.
if [[ -d "$app/Wrapper" ]]; then
  shopt -s nullglob
  bundles=("$app"/Wrapper/*.app)
  if [[ ${#bundles[@]} -ne 1 ]]; then
    echo "Error: expected exactly one .app inside Wrapper/." >&2
    exit 1
  fi
  app="${bundles[0]}"
fi

if [[ ! -f "$app/Info.plist" || -d "$app/Contents/MacOS" ]]; then
  echo "Error: not an iOS-style application bundle." >&2
  exit 1
fi
platform=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleSupportedPlatforms:0' "$app/Info.plist" 2>/dev/null || true)
if [[ "$platform" != iPhoneOS ]]; then
  echo "Error: expected iPhoneOS platform; found '${platform:-unknown}'." >&2
  exit 1
fi
name="$(basename "$app" .app)"
output="$output_dir/$name.ipa"
if [[ -e "$output" || -L "$output" ]]; then
  echo "Error: output already exists: $output" >&2
  exit 1
fi
work=$(mktemp -d "${TMPDIR:-/tmp}/app-to-ipa.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir "$work/Payload"
ditto "$app" "$work/Payload/$name.app"
(cd "$work" && zip -qry "$work/archive.ipa" Payload)
unzip -tq "$work/archive.ipa"
# Avoid silently overwriting an existing archive.
if ! (set -o noclobber; cat "$work/archive.ipa" > "$output"); then
  echo "Error: could not write $output" >&2
  exit 1
fi
printf 'IPA created: %s\n' "$output"
