#!/usr/bin/env bash
# Installs Neovim, fd, and tree-sitter build prerequisites system-wide.
set -euo pipefail

echo "Activating feature 'nvim'"

VERSION="${VERSION:-v0.13.0}"
TREE_SITTER_VERSION="${TREE_SITTER_VERSION:-v0.26.7}"
FD_VERSION="${FD_VERSION:-v10.5.2}"
INSTALL_DIR="/opt/nvim"
BIN_PATH="/usr/local/bin/nvim"
TREE_SITTER_BIN_PATH="/usr/local/bin/tree-sitter"
FD_BIN_PATH="/usr/local/bin/fd"

case "$(uname -m)" in
  x86_64 | amd64)
    ARCH="x86_64"
    TREE_SITTER_ARCH="x64"
    FD_ARCH="x86_64"
    ;;
  aarch64 | arm64)
    ARCH="arm64"
    TREE_SITTER_ARCH="arm64"
    FD_ARCH="aarch64"
    ;;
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

if ! command -v curl >/dev/null 2>&1 || ! command -v tar >/dev/null 2>&1 || ! command -v gzip >/dev/null 2>&1 || ! command -v cc >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update
    apt-get install -y --no-install-recommends ca-certificates curl tar gzip build-essential
    rm -rf /var/lib/apt/lists/*
  else
    echo "ERROR: curl, tar, gzip and a C compiler are required." >&2
    exit 1
  fi
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading Neovim ${VERSION} for ${ARCH}"
curl -fsSL "$URL" -o "${TMP_DIR}/nvim.tar.gz"
tar -xzf "${TMP_DIR}/nvim.tar.gz" -C "${TMP_DIR}"

echo "Downloading tree-sitter ${TREE_SITTER_VERSION} for linux-${TREE_SITTER_ARCH}"
curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/download/${TREE_SITTER_VERSION}/tree-sitter-linux-${TREE_SITTER_ARCH}.gz" -o "${TMP_DIR}/tree-sitter.gz"
gzip -dc "${TMP_DIR}/tree-sitter.gz" > "${TMP_DIR}/tree-sitter"
chmod +x "${TMP_DIR}/tree-sitter"
"${TMP_DIR}/tree-sitter" --version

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
install -m 0755 "${TMP_DIR}/tree-sitter" "$TREE_SITTER_BIN_PATH"

case "$FD_VERSION" in
  v*) FD_TAG="$FD_VERSION" ;;
  *) FD_TAG="v$FD_VERSION" ;;
esac

echo "Downloading fd ${FD_TAG} for ${FD_ARCH}"
curl -fsSL "https://github.com/sharkdp/fd/releases/download/${FD_TAG}/fd-${FD_TAG}-${FD_ARCH}-unknown-linux-gnu.tar.gz" -o "${TMP_DIR}/fd.tar.gz"
tar -xzf "${TMP_DIR}/fd.tar.gz" -C "${TMP_DIR}"
FD_SOURCE_DIR="${TMP_DIR}/fd-${FD_TAG}-${FD_ARCH}-unknown-linux-gnu"
[ -x "${FD_SOURCE_DIR}/fd" ] || {
  echo "ERROR: downloaded fd archive did not contain ${FD_SOURCE_DIR}/fd." >&2
  exit 1
}
install -m 0755 "${FD_SOURCE_DIR}/fd" "$FD_BIN_PATH"

echo "Neovim $("${BIN_PATH}" --version | head -n 2) installed."
echo "$("${TREE_SITTER_BIN_PATH}" --version) installed."
echo "$("${FD_BIN_PATH}" --version) installed."
