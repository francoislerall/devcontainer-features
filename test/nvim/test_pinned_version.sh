#!/usr/bin/env bash
# Scenario test: the requested pinned Neovim version is installed.
# Runs inside the container as the remote (non-root) user.
set -e

VERSION_OUTPUT="$(nvim --version | head -n 1)"
if [ "${VERSION_OUTPUT}" != "NVIM v0.11.4" ]; then
  echo "FAIL: expected NVIM v0.11.4, got '${VERSION_OUTPUT}'" >&2
  exit 1
fi

echo "Scenario test_pinned_version passed."
