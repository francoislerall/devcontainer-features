#!/usr/bin/env bash
# Tests for the opencode devcontainer Feature.
# Runs inside the container as the remote (non-root) user.
set -e

echo "Testing 'opencode' feature..."

# The CLI is on PATH.
if ! command -v opencode >/dev/null 2>&1; then
  echo "FAIL: 'opencode' is not on PATH" >&2
  exit 1
fi

# It runs and reports a version.
opencode --version

# It resolves into the current (non-root) user's home, not /root.
RESOLVED="$(command -v opencode)"
echo "Resolved opencode -> ${RESOLVED}"
if [ "$(id -u)" -ne 0 ] && [ "${RESOLVED}" = "/root/.opencode/bin/opencode" ]; then
  echo "FAIL: opencode resolved into /root while running as non-root" >&2
  exit 1
fi

# The real binary exists under the current user's home.
if [ ! -x "${HOME}/.opencode/bin/opencode" ]; then
  echo "FAIL: expected binary at ${HOME}/.opencode/bin/opencode" >&2
  exit 1
fi

# Nothing was installed for root by this feature.
if [ -e "/root/.opencode/bin/opencode" ]; then
  echo "FAIL: opencode was installed into /root" >&2
  exit 1
fi

# Persistence: data/config env vars point at the named-volume-backed path.
if [ -z "${OPENCODE_DATA_DIR:-}" ] || [ -z "${OPENCODE_CONFIG_DIR:-}" ]; then
  echo "FAIL: OPENCODE_DATA_DIR / OPENCODE_CONFIG_DIR are not set" >&2
  exit 1
fi
for d in "$OPENCODE_DATA_DIR" "$OPENCODE_CONFIG_DIR"; do
  if [ ! -d "$d" ]; then
    echo "FAIL: state dir missing: $d" >&2
    exit 1
  fi
  if [ ! -w "$d" ]; then
    echo "FAIL: state dir not writable by $(id -un): $d" >&2
    exit 1
  fi
done

echo "All opencode feature tests passed."
