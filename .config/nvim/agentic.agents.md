# Notes for future agents

## little-coder ACP bridge (agentic.nvim)

little-coder has **no native ACP support** (see itayinbarr/little-coder#58).
The only working integration is a bridge: `pi-acp` (the ACP server) spawns
little-coder through the `PI_ACP_PI_COMMAND` env var instead of `pi`.

Config lives in `lua/plugins/agentic.lua`:

- custom providers go under the **`acp_providers`** key — NOT `providers`
  (a wrong key is silently ignored and the plugin's health check then shows
  "Provider little-coder-acp not found in configuration"; user config is
  deep-merged over `config_default.lua`, so built-ins survive)
- provider `little-coder-acp`: `command = "pi-acp"`,
  `PI_ACP_PI_COMMAND = ~/.local/bin/little-coder-acp`,
  `PI_SKIP_VERSION_CHECK = "1"` (pi-acp would otherwise shell out to `npm view`
  with a 2s timeout)
- keymap `<leader>al` → `toggle_little_coder()`, which guards for missing
  pieces and shows setup instructions instead of failing with spawn ENOENT

### Why a wrapper script is required

pi-acp resolves `PI_ACP_PI_COMMAND` and calls `spawn(cmd, ["--mode", "rpc",
"--no-themes", ...])` — **no shell on Linux, and the value is treated as a
single executable path**. So you cannot put flags in the env var
(`PI_ACP_PI_COMMAND="little-coder --model foo"` fails). Model/thinking flags
must be baked into a wrapper:

```bash
#!/usr/bin/env bash
# ~/.local/bin/little-coder-acp
exec little-coder --thinking high --model strata/qwen4 "$@"
```

`chmod +x` it. The default model (`strata/qwen4`, `--thinking high`) comes
from the user's `~/.zshrc.local` little-coder alias; if that alias changes,
update the wrapper to match.

### Setting this up on a fresh machine

1. `npm install -g pi-acp` and install little-coder (both must be on PATH)
2. Create the wrapper above at `~/.local/bin/little-coder-acp`
3. Smoke-test: `~/.local/bin/little-coder-acp --mode rpc --no-themes </dev/null`
   should emit JSON lines and exit 0 with empty stderr
4. In nvim, `<leader>al` should open an Agentic session without an error notify

### Caveats

- The nvim config is shared across machines; keep the machine-specific
  existence checks in `toggle_little_coder()` (they are intentional, not
  clutter) and keep the wrapper path hardcoded to `$HOME/.local/bin/...`.
- pi-acp launches little-coder with `--no-extensions` + only little-coder's
  bundled extension set, so globally installed pi extensions will not load.
- If the bridge breaks after upgrading pi-acp or little-coder, check
  `PI_ACP_PI_COMMAND` handling in pi-acp first (it is a small
  `getPiCommand`/`spawn` path in `dist/index.js`), then reopen upstream per
  little-coder#58 with the version pair.