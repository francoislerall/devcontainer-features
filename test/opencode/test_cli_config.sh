#!/usr/bin/env bash
# Scenario test: OPENCODE_CLI_CONFIG_CONTENT is passed through to the
# container for OpenCode to apply as inline CLI settings.
# Runs inside the container as the remote (non-root) user.
set -e

if [ -z "${OPENCODE_CLI_CONFIG_CONTENT:-}" ]; then
  echo "FAIL: OPENCODE_CLI_CONFIG_CONTENT is not set" >&2
  exit 1
fi

for expected in 'dracula' 'opencode-vim@latest' 'full'; do
  if ! printf '%s' "${OPENCODE_CLI_CONFIG_CONTENT}" | grep -q "${expected}"; then
    echo "FAIL: OPENCODE_CLI_CONFIG_CONTENT missing '${expected}'" >&2
    exit 1
  fi
done

if command -v python3 >/dev/null 2>&1; then
  printf '%s' "${OPENCODE_CLI_CONFIG_CONTENT}" | python3 -m json.tool >/dev/null \
    || { echo "FAIL: OPENCODE_CLI_CONFIG_CONTENT is not valid JSON" >&2; exit 1; }
fi

echo "Scenario test_cli_config passed."
