#!/usr/bin/env bash
# Scenario test: structured options write cli.json into the config folder.
# Runs inside the container as the remote (non-root) user.
set -e

CLI_CONFIG="${OPENCODE_CONFIG_DIR}/cli.json"

if [ ! -f "${CLI_CONFIG}" ]; then
  echo "FAIL: CLI config missing: ${CLI_CONFIG}" >&2
  exit 1
fi

if ! grep -q '"https://opencode.ai/v2/cli.json"' "${CLI_CONFIG}"; then
  echo "FAIL: CLI config missing \$schema" >&2
  exit 1
fi

if ! grep -q '"name": "dracula"' "${CLI_CONFIG}"; then
  echo "FAIL: CLI config missing theme.name from 'themeName' option" >&2
  exit 1
fi

if ! grep -q '"opencode-vim@latest"' "${CLI_CONFIG}"; then
  echo "FAIL: CLI config missing plugin from 'plugins' option" >&2
  exit 1
fi

if ! grep -q '"paste": "full"' "${CLI_CONFIG}"; then
  echo "FAIL: CLI config missing prompt.paste from 'promptPaste' option" >&2
  exit 1
fi

if command -v python3 >/dev/null 2>&1; then
  python3 -m json.tool "${CLI_CONFIG}" >/dev/null \
    || { echo "FAIL: CLI config is not valid JSON: ${CLI_CONFIG}" >&2; exit 1; }
fi

echo "Scenario test_cli_config passed."
