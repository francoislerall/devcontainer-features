#!/usr/bin/env bash
# Scenario test: the requested pinned fd version is installed.
# Runs inside the container as the remote (non-root) user.
set -e

FD_OUTPUT="$(fd --version)"
if [ "${FD_OUTPUT}" != "fd 10.2.0" ]; then
  echo "FAIL: expected fd 10.2.0, got '${FD_OUTPUT}'" >&2
  exit 1
fi

echo "Scenario test_pinned_fd_version passed."
