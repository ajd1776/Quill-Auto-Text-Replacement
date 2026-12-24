#!/bin/bash
# Prints docs/manual/manual.html to docs/Quill-Manual.pdf. Needs Google Chrome.
set -euo pipefail
cd "$(dirname "$0")/.."
profile=$(mktemp -d)
trap 'rm -rf "$profile"' EXIT
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --disable-gpu --no-first-run \
  --user-data-dir="$profile" --no-pdf-header-footer --generate-pdf-document-outline \
  --print-to-pdf="$PWD/docs/Quill-Manual.pdf" "file://$PWD/docs/manual/manual.html"
