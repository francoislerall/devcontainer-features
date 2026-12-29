#!/usr/bin/env bash
# Tests for the neovim devcontainer Feature.
# Runs inside the container as the remote (non-root) user.
set -e

echo "Testing 'neovim' feature..."

if ! command -v nvim >/dev/null 2>&1; then
  echo "FAIL: 'nvim' is not on PATH" >&2
  exit 1
fi

nvim --version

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
printf 'vim.g.neovim_feature_config_loaded = true\n' > "${CONFIG_DIR}/init.lua"
nvim --headless +'lua assert(vim.g.neovim_feature_config_loaded == true)' +qa
rm -f "${CONFIG_DIR}/init.lua"

echo "All neovim feature tests passed."
