#!/usr/bin/env bash
# Devcontainer Feature: OpenCode CLI
# Installs the OpenCode 2 CLI for the non-root container user.
# Runs as root during the image build, but the installer is executed as the
# target user so the binary lands in that user's $HOME/.opencode/bin.
set -euo pipefail

REMOTE_USER_OPTION="${REMOTEUSER:-auto}"

echo "Activating feature 'opencode'"

# ---------------------------------------------------------------------------
# Resolve the non-root user to install for.
# ---------------------------------------------------------------------------
is_valid_user() {
  [ -n "${1:-}" ] && [ "$1" != "root" ] && getent passwd "$1" >/dev/null 2>&1
}

first_non_root_user() {
  getent passwd | awk -F: '($3 >= 1000) && ($1 != "nobody") { print $1; exit }'
}

resolve_user() {
  local candidate
  for candidate in \
    "$REMOTE_USER_OPTION" \
    "${_REMOTE_USER:-}" \
    "${_CONTAINER_USER:-}" \
    "vscode"; do
    if [ "$candidate" = "auto" ] || [ -z "$candidate" ]; then
      continue
    fi
    if is_valid_user "$candidate"; then
      echo "$candidate"
      return 0
    fi
  done

  first_non_root_user
}

TARGET_USER="$(resolve_user)"

if ! is_valid_user "$TARGET_USER"; then
  echo "ERROR: Could not determine a non-root user to install OpenCode for." >&2
  echo "       Set the 'remoteUser' option to a valid user name." >&2
  exit 1
fi

TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
echo "Installing OpenCode for user '${TARGET_USER}' (home: ${TARGET_HOME})"

# ---------------------------------------------------------------------------
# Install as the target user.
# --no-modify-path keeps the user's shell rc files untouched; we wire PATH
# up ourselves via /usr/local/bin below.
# ---------------------------------------------------------------------------
if [ ! -d "$TARGET_HOME" ]; then
  echo "WARNING: home directory ${TARGET_HOME} does not exist for ${TARGET_USER}; creating it." >&2
  mkdir -p "$TARGET_HOME"
  chown "${TARGET_USER}:" "$TARGET_HOME" 2>/dev/null || true
fi

su -s /bin/bash "$TARGET_USER" -c \
  'curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path'

INSTALL_DIR="${TARGET_HOME}/.opencode/bin"

if [ ! -x "${INSTALL_DIR}/opencode" ]; then
  echo "ERROR: OpenCode binary not found at ${INSTALL_DIR}/opencode after install." >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# Make the CLI available on the default PATH.
# Symlink into /usr/local/bin so no shell config is required.
# ---------------------------------------------------------------------------
for bin in opencode opencode2; do
  if [ -e "${INSTALL_DIR}/${bin}" ]; then
    ln -sf "${INSTALL_DIR}/${bin}" "/usr/local/bin/${bin}"
  fi
done

# ---------------------------------------------------------------------------
# Persist OpenCode data + global config across container rebuilds.
# The feature's 'mounts' backs /usr/local/share/opencode with a named volume
# (stable across --remove-existing-container), and containerEnv points
# OPENCODE_DATA_DIR / OPENCODE_CONFIG_DIR here. Ensure the target user owns it
# so OpenCode can write as non-root.
# ---------------------------------------------------------------------------
OPENCODE_STATE_DIR="/usr/local/share/opencode"
mkdir -p "${OPENCODE_STATE_DIR}/data" "${OPENCODE_STATE_DIR}/config"
chown -R "${TARGET_USER}:" "${OPENCODE_STATE_DIR}"

echo "OpenCode $(su -s /bin/bash "$TARGET_USER" -c 'opencode --version' 2>/dev/null || echo '(version unknown)') installed."
echo "OpenCode data/config persist under ${OPENCODE_STATE_DIR} (named volume)."
echo "Run 'opencode' from any workspace to start. Project config lives in ./opencode.json and ./.opencode/."
