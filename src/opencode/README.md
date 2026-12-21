# OpenCode CLI (opencode)

Installs the [OpenCode 2](https://opencode.ai/v2/docs) CLI for the **non-root**
container user and puts `opencode` on `PATH`.

- Installs as the non-root user; the binary lives in `~/.opencode/bin`.
- Symlinks the binary into `/usr/local/bin` — no shell config changes needed.
- Persists auth + global config on a per-container named volume.
- Project config stays per-workspace.

## Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `remoteUser` | string | `auto` | Non-root user to install for. `auto` resolves to the devcontainer `remoteUser`, then `containerUser`, then `vscode`. |

CLI settings are not individual options; pass them via OpenCode's
`OPENCODE_CLI_CONFIG_CONTENT` env var (see below).

## Usage

```sh
devcontainer up --workspace-folder . \
  --additional-features '{"ghcr.io/francoislerall/devcontainer-features/opencode:1":{"remoteUser":"auto"}}' \
  --remote-env 'OPENCODE_CLI_CONFIG_CONTENT={"theme":{"name":"tokyonight"}}'
```

When developing the feature locally, point `--additional-features` at
`{"opencode":{"path":"./src/opencode"}}` instead of the published artifact.
`--remote-env` is repeatable and maps to `remoteEnv`; it applies to terminals
and sub-processes and can be changed without rebuilding.

## Configuration

OpenCode CLI settings live in its inline-config env var, which holds raw JSON
merged over any global `cli.json`:

```jsonc
"containerEnv": {
  "OPENCODE_CLI_CONFIG_CONTENT": "{\"theme\":{\"name\":\"tokyonight\"},\"plugins\":[\"opencode-vim@latest\"]}"
}
```

To reuse your host config instead, bind-mount it in your own `devcontainer.json`
(`${localEnv:...}` can't be referenced from Feature metadata):

```jsonc
"mounts": [
  { "source": "${localEnv:HOME}/.config/opencode", "target": "/usr/local/share/opencode/config", "type": "bind" }
]
```

## Persistence

Runtime state is relocated off the ephemeral home dir onto a per-container
named volume (`opencode-${devcontainerId}`), so auth + settings survive rebuilds
(but not a volume-pruning teardown):

| State | Env var | Location |
| --- | --- | --- |
| Data / auth | `OPENCODE_DATA_DIR` | `/usr/local/share/opencode/data` |
| Global config | `OPENCODE_CONFIG_DIR` | `/usr/local/share/opencode/config` |

## Per-workspace configuration

Project config lives in the workspace itself (`opencode.json` / `opencode.jsonc`
or `.opencode/opencode.json(c)`, plus `.opencode/` for agents, commands, skills,
and plugins) and overrides the global config.
