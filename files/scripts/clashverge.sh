#!/usr/bin/env bash
set -euo pipefail

REPO="clash-verge-rev/clash-verge-rev"

echo "Resolving latest release tag..."
TAG=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/${REPO}/releases/latest")
TAG=${TAG##*/}
VERSION=${TAG#v}

if [[ -z "$VERSION" || "$VERSION" == "latest" ]]; then
  echo "ERROR: Could not resolve latest release tag."
  exit 1
fi

FILENAME="Clash.Verge-${VERSION}-1.x86_64.rpm"
DOWNLOAD_URL="https://github.com/${REPO}/releases/download/${TAG}/${FILENAME}"

echo "Found RPM:"
echo "$DOWNLOAD_URL"

RPM_PATH=$(mktemp --tmpdir clash-verge-XXXXXX.rpm)
trap 'rm -f "$RPM_PATH"' EXIT

echo "Downloading $FILENAME..."
curl --fail --location --retry 3 --output "$RPM_PATH" "$DOWNLOAD_URL"

echo "Done."

dnf -y install --setopt=install_weak_deps=False --disablerepo="*" "$RPM_PATH"
dnf clean all
