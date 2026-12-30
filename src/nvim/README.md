# Neovim (nvim)

Installs a pinned [Neovim](https://neovim.io/) release, the
[`fd`](https://github.com/sharkdp/fd) find replacement, and the build
prerequisites for `nvim-treesitter` system-wide, and puts `nvim`, `fd`, and
`tree-sitter` on `PATH`.

- Installs Neovim under `/opt/nvim` and symlinks `/usr/local/bin/nvim`.
- Installs `fd` (a `telescope.nvim` dependency) at `/usr/local/bin/fd`.
- Installs tree-sitter CLI `v0.26.7` at `/usr/local/bin/tree-sitter`.
- Installs a C compiler and other build tools needed to compile parsers.
- Supports glibc-based Linux `x86_64` and `arm64` (Debian/Ubuntu).
- Supports version pinning and the `stable` release channel.
- Does not install or copy host configuration; mount it from `devcontainer.json`.

## Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `version` | string | `v0.13.0` | Neovim release tag to install (for example `v0.13.0`), or `stable` for the latest stable release. |
| `fd_version` | string | `v10.5.2` | `fd` release tag to install (for example `v10.5.2`). |

## Usage

```jsonc
{
  "features": {
    "ghcr.io/francoislerall/devcontainer-features/nvim:1": {
      "version": "v0.13.0"
    }
  }
}
```

## Reusing host configuration

Dev Container Features cannot reference host paths from their metadata. Mount
your host config in `devcontainer.json` instead. Neovim reads configuration
from `$XDG_CONFIG_HOME/nvim`, which defaults to `~/.config/nvim`.

```jsonc
{
  "remoteUser": "vscode",
  "features": {
    "ghcr.io/francoislerall/devcontainer-features/nvim:1": {}
  },
  "mounts": [
    "source=${localEnv:HOME}/.config/nvim,target=/home/vscode/.config/nvim,type=bind,readonly"
  ]
}
```

- Adjust the target path to the home directory of your `remoteUser`.
- `readonly` keeps container edits from changing host files; remove it if you
  want changes made inside the container to sync back to the host.
- Neovim configuration is executable code. Only mount the config directory
  itself and avoid storing secrets in it.

Plugins and runtime state stay container-local by default:

| Path | Contents | Default |
| --- | --- | --- |
| `~/.config/nvim` | Configuration | Host bind mount |
| `~/.local/share/nvim` | Plugin and site data | Container-local |
| `~/.local/state/nvim` | Runtime state | Container-local |
| `~/.cache/nvim` | Cache | Container-local |

A plugin manager recreates plugin data in the container from the mounted
configuration. Mount the data/state directories too only when shared state is
intentional; container-side plugin updates would then modify host files.
