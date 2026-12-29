#!/usr/bin/env bash
# Installs a pinned Neovim release system-wide.
set -euo pipefail

echo "Activating feature 'neovim'"

VERSION="${VERSION:-v0.13.0}"
INSTALL_DIR="/opt/nvim"
BIN_PATH="/usr/local/bin/nvim"

case "$(uname -m)" in
  x86_64 | amd64) ARCH="x86_64" ;;
  aarch64 | arm64) ARCH="arm64" ;;
  *)
    echo "ERROR: unsupported architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

if [ "$VERSION" = "stable" ]; then
  URL="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${ARCH}.tar.gz"
else
  case "$VERSION" in
    v*) TAG="$VERSION" ;;
    *) TAG="v$VERSION" ;;
  esac
  URL="https://github.com/neovim/neovim/releases/download/${TAG}/nvim-linux-${ARCH}.tar.gz"
fi

if ! command -v curl >/dev/null 2>&1 || ! command -v tar >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update
    apt-get install -y --no-install-recommends ca-certificates curl tar
    rm -rf /var/lib/apt/lists/*
  else
    echo "ERROR: curl and tar are required to install Neovim." >&2
    exit 1
  fi
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading Neovim ${VERSION} for ${ARCH}"
curl -fsSL "$URL" -o "${TMP_DIR}/nvim.tar.gz"
tar -xzf "${TMP_DIR}/nvim.tar.gz" -C "${TMP_DIR}"

SOURCE_DIR="${TMP_DIR}/nvim-linux-${ARCH}"
[ -x "${SOURCE_DIR}/bin/nvim" ] || {
  echo "ERROR: downloaded archive did not contain ${SOURCE_DIR}/bin/nvim." >&2
  exit 1
}

mkdir -p "$(dirname "$INSTALL_DIR")"
rm -rf "$INSTALL_DIR"
mv "$SOURCE_DIR" "$INSTALL_DIR"
chmod -R a+rX "$INSTALL_DIR"
mkdir -p "$(dirname "$BIN_PATH")"
ln -sf "${INSTALL_DIR}/bin/nvim" "$BIN_PATH"

echo "Neovim $("${BIN_PATH}" --version | head -n 1) installed."
