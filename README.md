# Dev Container Features

A collection of [Dev Container Features](https://containers.dev/features).

| Feature                              | Description                                                |
| ------------------------------------ | ---------------------------------------------------------- |
| [`opencode`](src/opencode/README.md) | Installs the OpenCode CLI for the non-root container user. |

## Security practices

A dev container is still a container, and its configuration is executable
code. Treat `.devcontainer/` like any other code you review, and follow these
practices.

### Avoid Docker-outside-of-Docker

Do **not** mount the host Docker socket into the container:

```jsonc
// DON'T
{
  "mounts": [
    "source=/var/run/docker.sock,target=/var/run/docker.sock,type=bind",
  ],
}
```

```jsonc
// AND DON'T
{
  "features": [
    "ghcr.io/devcontainers/features/docker-outside-of-docker:1": {},
  ],
}
```

Anything with access to the Docker socket can start a container as `root`, mount
the host filesystem, and escape the dev container entirely — the "container"
boundary is effectively gone. Prefer one of these instead:

- Run builds/tests on the host or in CI.
- Use Docker-in-Docker (`docker-in-docker` feature) when you truly need Docker
  inside the dev container.
- Use rootless Docker or Podman where possible.

### Run as a non-root user

Set `remoteUser` (or `containerUser`) to an unprivileged user. Most base images
already provide a `vscode` user; use it. Only grant `sudo` when a task needs it.

### Don't leak host credentials

- Never bind-mount `~/.ssh`, `~/.aws`, `~/.config/gh`, `~/.docker`, or similar
  host credential directories.
- Do not hardcode tokens, keys, or passwords in `devcontainer.json`,
  `Dockerfile`, or `postCreateCommand`.
- Pass secrets through Dev Container [secrets](https://containers.dev/implementors/json_reference/#secrets)
  or a secret manager, and keep them out of the image layers and shell history.
- Prefer per-container volumes (as the `opencode` feature does) over host paths
  for tool auth state.

### Avoid privileged containers and extra capabilities

- Add hardening flags where supported:

  ```jsonc
  {
    "runArgs": ["--security-opt=no-new-privileges", "--cap-drop=ALL"],
  }
  ```

  (add back only the specific capabilities your workload needs).

### Pin and verify what you run

- Pin features and images to a version or digest rather than `latest`, and
  commit `devcontainer-lock.json` so installs are reproducible.
- Only reference features from registries you trust.
- Review `postCreateCommand`, `onCreateCommand`, `initializeCommand`, and
  `updateContentCommand` — they run automatically and can execute arbitrary
  code (including on the **host** for `initializeCommand`).
- Keep base images and features up to date; rebuild regularly to pick up
  security fixes.

### Limit exposure

- Don't publish ports on `0.0.0.0` unless intentional; bind to `127.0.0.1` for
  local-only services.
- Mount only the workspace directory, not broad host paths like `/`, `$HOME`,
  or `/var/run`.
- Prefer `--network=none` or a restricted network for untrusted code, and run
  untrusted dependencies in a throwaway container.

## License

See the repository license.
