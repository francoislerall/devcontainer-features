#!/usr/bin/env bash
# Installs the OpenCode 2 CLI for the non-root container user.
# Runs as root; the installer executes as the target user so the binary
# lands in that user's ~/.opencode/bin.
set -euo pipefail

echo "Activating feature 'opencode'"

# Resolve the user: remoteUser option -> _REMOTE_USER -> _CONTAINER_USER -> vscode -> first UID >= 1000.
is_valid_user() { [ -n "${1:-}" ] && [ "$1" != root ] && getent passwd "$1" >/dev/null 2>&1; }

resolve_user() {
  local c
  for c in "${REMOTEUSER:-}" "${_REMOTE_USER:-}" "${_CONTAINER_USER:-}" vscode; do
    [ -z "$c" ] || [ "$c" = auto ] && continue
    is_valid_user "$c" && { echo "$c"; return 0; }
  done
  getent passwd | awk -F: '$3 >= 1000 && $1 != "nobody" { print $1; exit }'
}

TARGET_USER="$(resolve_user)"
is_valid_user "$TARGET_USER" || { echo "ERROR: could not resolve a non-root user; set 'remoteUser'." >&2; exit 1; }

TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
echo "Installing OpenCode for '${TARGET_USER}' (home: ${TARGET_HOME})"

mkdir -p "$TARGET_HOME"
chown "${TARGET_USER}:" "$TARGET_HOME" 2>/dev/null || true

# Install as the target user; --no-modify-path leaves shell rc files untouched
# (PATH is wired up via the /usr/local/bin symlink below).
su -s /bin/bash "$TARGET_USER" -c \
  'curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path'

INSTALL_DIR="${TARGET_HOME}/.opencode/bin"
[ -x "${INSTALL_DIR}/opencode" ] || { echo "ERROR: opencode not found at ${INSTALL_DIR}/opencode." >&2; exit 1; }

ln -sf "${INSTALL_DIR}/opencode" /usr/local/bin/opencode

# Persist data + config on the named-volume-backed dir (see 'mounts'/'containerEnv').
OPENCODE_STATE_DIR="/usr/local/share/opencode"
mkdir -p "${OPENCODE_STATE_DIR}/data" "${OPENCODE_STATE_DIR}/config"
chown -R "${TARGET_USER}:" "${OPENCODE_STATE_DIR}"

echo "OpenCode $(su -s /bin/bash "$TARGET_USER" -c 'opencode --version' 2>/dev/null || echo '(unknown)') installed."

OPENCODE_STATE_DIR="/usr/local/share/opencode"
mkdir -p \
  "${OPENCODE_STATE_DIR}/data" \
  "${OPENCODE_STATE_DIR}/config" \
  "${OPENCODE_STATE_DIR}/state"
chown -R "${TARGET_USER}:" "${OPENCODE_STATE_DIR}"

cat > /usr/local/bin/opencode-pass <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

opencode service set hostname 0.0.0.0
opencode service set port 4096

if [[ -n "${OPENCODE_SERVER_PASSWORD:-}" ]]; then
  opencode service set password "${OPENCODE_SERVER_PASSWORD}"
fi

opencode service start
EOF

chmod 0755 /usr/local/bin/opencode-pass
