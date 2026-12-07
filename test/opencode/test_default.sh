#!/usr/bin/env bash
# Scenario test: default options on Ubuntu.
# Runs inside the container as the remote (non-root) user.
set -e

opencode --version

RESOLVED="$(command -v opencode)"
echo "Resolved opencode -> ${RESOLVED}"

if [ ! -x "${HOME}/.opencode/bin/opencode" ]; then
  echo "FAIL: expected binary at ${HOME}/.opencode/bin/opencode" >&2
  exit 1
fi

if [ "$(id -u)" -ne 0 ] && [ "${RESOLVED}" = "/root/.opencode/bin/opencode" ]; then
  echo "FAIL: opencode resolved into /root while running as non-root" >&2
  exit 1
fi

# Persistence env vars point at the volume-backed state dirs.
for d in "${OPENCODE_DATA_DIR:-}" "${OPENCODE_CONFIG_DIR:-}"; do
  if [ -z "$d" ] || [ ! -d "$d" ] || [ ! -w "$d" ]; then
    echo "FAIL: state dir missing/unwritable: ${d}" >&2
    exit 1
  fi
done

echo "Scenario test_default passed."
