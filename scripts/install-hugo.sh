#!/bin/sh
# Download the pinned Hugo (extended) release into .tools/hugo.
set -eu
VERSION="0.171.0"
cd "$(dirname "$0")/.."
mkdir -p .tools
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) ASSET="hugo_extended_${VERSION}_linux-amd64.tar.gz" ;;
  Linux-aarch64) ASSET="hugo_extended_${VERSION}_linux-arm64.tar.gz" ;;
  Darwin-*) ASSET="hugo_extended_${VERSION}_darwin-universal.tar.gz" ;;
  *) echo "Unsupported platform; install Hugo ${VERSION} extended manually." >&2; exit 1 ;;
esac
curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v${VERSION}/${ASSET}" | tar -xz -C .tools hugo
.tools/hugo version
