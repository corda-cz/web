#!/bin/sh
# Build the site and render screenshots of all visual variants into ./nahledy/.
# Requires the local tools in .tools/ (Hugo, Python venv with Playwright, Chromium
# libraries extracted into .tools/sysroot); see README.md.
set -eu
cd "$(dirname "$0")/.."
export HUGO_CACHEDIR="$PWD/.tools/hugo_cache"
.tools/hugo --gc --minify --quiet
LD_LIBRARY_PATH="$PWD/.tools/sysroot/usr/lib64" \
PLAYWRIGHT_BROWSERS_PATH="$PWD/.tools/pw" \
  .tools/venv/bin/python scripts/nahledy.py 2>&1 | grep -v -e 'dbus' -e '^\[' || true
