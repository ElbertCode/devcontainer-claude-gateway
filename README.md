# claude-gateway

A devcontainer feature that sets up the Claude Code editor extension to use an LLM gateway (e.g. LiteLLM) on the host.
It contains no secrets.

## Use

```jsonc
"features": {
  "ghcr.io/elbertcode/devcontainer-claude-gateway/claude-gateway:1": {}
},
"runArgs": [
  // the gateway listens on the host's [::1]:4000; forward only that port (rootless Podman)
  "--network=pasta:-T,4000",
  "--secret=llm_gateway_key,type=env,target=LLM_GATEWAY_KEY"
]
```

A feature can't set `runArgs`, so these two lines belong in each project. Create the secret once on the host:
`podman secret create llm_gateway_key -`. After replacing it, stop and reopen the container; no rebuild is needed.

## Options

| Option | Default | Meaning |
|---|---|---|
| `url` | `http://localhost:4000` | gateway address, as seen from inside the container |
| `keyCommand` | `printenv LLM_GATEWAY_KEY` | command that prints the gateway key |

A gateway on another machine needs no port forwarding. Use `https`, because the key is sent with every request:

```jsonc
"features": {
  "ghcr.io/elbertcode/devcontainer-claude-gateway/claude-gateway:1": { "url": "https://llm.example.org", "keyCommand": "printenv MY_KEY" }
},
"runArgs": ["--secret=my_secret,type=env,target=MY_KEY"]
```

For another local port, change it both in `url` and in `--network=pasta:-T,PORT`. Never put the key itself in
`keyCommand`: options become part of the image.

The devcontainer CLI evaluates options as shell code during the build. In `keyCommand`, write `\\$` for `$` and `\\\"`
for `"`, or keep to simple commands like `printenv MY_KEY` or `cat /run/secrets/my_key`:

```jsonc
"keyCommand": "printf %s \\\"\\$MY_KEY\\\""
```

## What it does

- installs the `anthropic.claude-code` extension
- sets the default model and Claude Code's telemetry switches as environment variables
- writes the gateway address and the command that reads the key to `/etc/claude-code/managed-settings.json`
- keeps chats, memory and settings in a volume at `/var/lib/claude-code` (`CLAUDE_CONFIG_DIR`)

## Change it in one project

Environment variables and mounts in the project's `devcontainer.json` win over the feature's:

```jsonc
"containerEnv": { "ANTHROPIC_MODEL": "anthropic/claude-opus-5-6" },
"mounts": ["source=my-volume,target=/var/lib/claude-code,type=volume"]
```

The default volume name depends on the project's path. Set your own, as above, to keep chats when the folder moves.

## Publish

Pushing a change under `src/` to `main` runs `.github/workflows/release.yaml`, which publishes the feature to
`ghcr.io/elbertcode/devcontainer-claude-gateway/claude-gateway`. Raise `version` in `devcontainer-feature.json` for every change; an existing
version is not published again.
