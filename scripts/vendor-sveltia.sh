#!/bin/sh
# Copies the pinned Sveltia CMS bundle into static/admin/, so the admin page (which holds a GitHub write
# token once the skautIS login is on) does not run a script from a third-party CDN.
#
#   scripts/vendor-sveltia.sh            # download, verify sha512, copy
#
# To upgrade: change VERSION and INTEGRITY below (INTEGRITY: curl https://registry.npmjs.org/@sveltia/cms/<version>
# and read dist.integrity), run the browser test of the skautis-sveltia-bridge repository against the new
# version FIRST (its tests/e2e/run.py pins the same version), then run this script and commit the result.
set -eu

VERSION="5.3.0"
INTEGRITY="sha512-K2KqfP7rOWUrytwZEpJZ4uV6UOn9gIyGadUu+5qQ0DcBSbZtoVHPk74yKQ5kIKY9/oTdGgkmmfCwLZEztzZsAA=="

here="$(cd "$(dirname "$0")/.." && pwd)"
dest="$here/static/admin"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl --fail --silent --show-error --location --max-time 180 \
  --output "$tmp/cms.tgz" "https://registry.npmjs.org/@sveltia/cms/-/cms-${VERSION}.tgz"

actual="sha512-$(openssl dgst -sha512 -binary "$tmp/cms.tgz" | base64 -w0)"
if [ "$actual" != "$INTEGRITY" ]; then
  echo "Integrity check FAILED for @sveltia/cms@${VERSION}" >&2
  echo "  expected $INTEGRITY" >&2
  echo "  actual   $actual" >&2
  exit 1
fi

tar -xzf "$tmp/cms.tgz" -C "$tmp"
rm -rf "$dest/chunks"
cp "$tmp/package/dist/sveltia-cms.js" "$dest/sveltia-cms.js"
mkdir -p "$dest/chunks"
# No source maps (30 MB), no ES module build (the page loads the classic script).
(cd "$tmp/package/dist/chunks" && find . -type f ! -name '*.map' -exec cp --parents {} "$dest/chunks/" \;)
cp "$tmp/package/LICENSE.txt" "$dest/sveltia-cms.LICENSE.txt"
echo "Vendored @sveltia/cms@${VERSION} into static/admin/ ($(du -sh "$dest" | cut -f1))."
