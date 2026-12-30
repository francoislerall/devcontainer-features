#!/usr/bin/env bash
# Tests for the nvim devcontainer Feature.
# Runs inside the container as the remote (non-root) user.
set -e

echo "Testing 'nvim' feature..."

if ! command -v nvim >/dev/null 2>&1; then
  echo "FAIL: 'nvim' is not on PATH" >&2
  exit 1
fi

nvim --version

if ! command -v tree-sitter >/dev/null 2>&1; then
  echo "FAIL: 'tree-sitter' is not on PATH" >&2
  exit 1
fi

tree-sitter --version

if ! command -v fd >/dev/null 2>&1; then
  echo "FAIL: 'fd' is not on PATH" >&2
  exit 1
fi

fd --version

if ! command -v cc >/dev/null 2>&1; then
  echo "FAIL: a C compiler is not on PATH" >&2
  exit 1
fi

cc --version

if [ ! -x /opt/nvim/bin/nvim ]; then
  echo "FAIL: Neovim is not installed under /opt/nvim" >&2
  exit 1
fi

if [ "$(readlink -f /usr/local/bin/nvim)" != "/opt/nvim/bin/nvim" ]; then
  echo "FAIL: /usr/local/bin/nvim does not resolve to /opt/nvim/bin/nvim" >&2
  exit 1
fi

nvim --headless +'lua assert(vim.fn.has("nvim") == 1)' +qa

CONFIG_DIR="${XDG_CONFIG_HOME:-${HOME}/.config}/nvim"
mkdir -p "${CONFIG_DIR}"
printf 'vim.g.nvim_feature_config_loaded = true\n' > "${CONFIG_DIR}/init.lua"
nvim --headless +'lua assert(vim.g.nvim_feature_config_loaded == true)' +qa
rm -f "${CONFIG_DIR}/init.lua"

echo "All nvim feature tests passed."
