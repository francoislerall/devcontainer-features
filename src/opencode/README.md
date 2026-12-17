# OpenCode CLI (opencode)

Installs the [OpenCode 2](https://opencode.ai/v2/docs) CLI for the **non-root**
container user and makes `opencode` available on `PATH`.

- Installs as the non-root user, the binary lives in that user's
  `~/.opencode/bin`.
- Symlinks the binary into `/usr/local/bin`, no shell config changes are
  needed.
- Persists auth + global config on a per-container named volume (see
  [Persistence](#persistence)), so they survive `--remove-existing-container`.
- Project config is **per workspace** (see [Per-workspace configuration](#per-workspace-configuration)).

## Options

| Option               | Type   | Default | Description                                                           |
| -------------------- | ------ | ------- | --------------------------------------------------------------------- |
| `remoteUser`         | string | `auto`  | Non-root user to install for. `auto` resolves to the devcontainer `remoteUser`, then `containerUser`, then `vscode`. |
| `plugins`            | string | `""`    | Comma-separated CLI plugins → `plugins` (e.g. `opencode-vim@latest`). |
| `themeName`          | string | `""`    | Terminal theme name → `theme.name` (e.g. `tokyonight`).               |
| `sessionThinking`    | string | `""`    | How to show agent thinking → `session.thinking` (e.g. `show`).        |
| `sessionVerbosity`   | string | `""`    | Session verbosity → `session.verbosity` (e.g. `medium`).              |
| `sessionPermissions` | string | `""`    | Permission prompt behaviour → `session.permissions` (e.g. `prompt`).  |
| `tabsMode`           | string | `""`    | Tabs display mode → `tabs.mode` (e.g. `on`).                          |
| `diffsView`          | string | `""`    | Diff view style → `diffs.view` (e.g. `auto`).                         |
| `promptPaste`        | string | `""`    | Paste handling mode → `prompt.paste` (e.g. `full`).                   |

## Usage

While developing locally, reference the feature by path:

```jsonc
// .devcontainer/devcontainer.json
{
  "features": {
    "opencode": { "path": "./src/opencode" },
  },
}
```

With `devcontainer up --additional-features` (published OCI artifact):

```sh
devcontainer up --workspace-folder . \
  --additional-features '{"registry.greendelta.com/tools/devcontainer-features/opencode:1":{}}'
```

To override the user:

```sh
devcontainer up --workspace-folder . \
  --additional-features '{"registry.greendelta.com/tools/devcontainer-features/opencode:1":{"remoteUser":"myuser"}}'
```

## Persistence

OpenCode's runtime state lives in the container's home by default, which is
wiped when the container is removed. This feature relocates that state onto a
**per-container named volume** so it survives rebuilds:

| State        | Relocated via        | Location                                  |
| ------------ | -------------------- | ----------------------------------------- |
| Data / auth  | `OPENCODE_DATA_DIR`  | `/usr/local/share/opencode/data`          |
| Global config| `OPENCODE_CONFIG_DIR`| `/usr/local/share/opencode/config`        |

The volume is named `opencode-${devcontainerId}`, so each dev container gets
its own isolated auth and settings (stable across `--remove-existing-container`
and image rebuilds).

> **Note:** the volume is removed with `docker volume rm` or a full
> `devcontainer` teardown that prunes volumes — not by a plain container
> removal.

## CLI config

No CLI config is written by default. Set one or more of the structured options
above and the feature writes a `cli.json` into
`/usr/local/share/opencode/config/cli.json` (only the fields you set are
included; `$schema` is always present):

```jsonc
// .devcontainer/devcontainer.json
{
  "features": {
    "opencode": {
      "plugins": "opencode-vim@latest",
      "themeName": "tokyonight",
      "sessionThinking": "show",
      "sessionVerbosity": "medium",
      "sessionPermissions": "prompt",
      "tabsMode": "on",
      "diffsView": "auto",
      "promptPaste": "full"
    }
  }
}
```

This produces:

```jsonc
// /usr/local/share/opencode/config/cli.json
{
  "$schema": "https://opencode.ai/v2/cli.json",
  "plugins": ["opencode-vim@latest"],
  "theme": { "name": "tokyonight" },
  "session": { "thinking": "show", "verbosity": "medium", "permissions": "prompt" },
  "tabs": { "mode": "on" },
  "diffs": { "view": "auto" },
  "prompt": { "paste": "full" }
}
```

The config folder lives on the named volume, so the file persists across
rebuilds. When any option is set, the file is written on every build,
overwriting any previous content.

## Per-workspace configuration

OpenCode merges config from several locations. Project config lives in the
workspace itself and overrides the global `~/.config/opencode` config, so each
workspace carries its own settings:

```
my-project/
├── opencode.jsonc     # project config (model, permissions, agents, ...)
└── .opencode/         # per-project agents, commands, skills, plugins
    ├── agents/
    ├── commands/
    ├── skills/
    └── plugins/
```

- `opencode.json` and `opencode.jsonc` are both supported (use `.jsonc` for
  comments and trailing commas). Project config can also live at
  `.opencode/opencode.json(c)`.
- Precedence, lowest → highest: global `~/.config/opencode` → ancestor project
  configs → the current project's config → system `/etc/opencode`. Managed
  (MDM) settings outrank everything.

Just commit these alongside your project. No feature setup is required.

## Publishing (manual)

The feature is published as an OCI artifact to
`registry.greendelta.com`. Publish manually from the repository root:

```sh
docker login registry.greendelta.com
devcontainer features publish ./src \
  --registry registry.greendelta.com \
  --namespace tools/devcontainer-features
```

This tags the artifact based on the `version` in
`src/opencode/devcontainer-feature.json` (e.g. `1`, `1.0`, `1.0.0`).
Bump `version` before re-publishing changes.
