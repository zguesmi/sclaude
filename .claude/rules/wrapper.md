---
paths:
  - "sclaude"
---

# Wrapper

The `sclaude` script itself: what it owns, and how it hands off to `sbx`.

- Its job is the kit list and the sandbox name. Delete features rather than reimplement `sbx`. `"$@"`
  reaches `sbx run` unparsed; don't route flags host-side.
- Auth is sbx's global `anthropic` secret, stored by `/login` in any sandbox. `sclaude` never
  touches it.
- `sbx run` resolves by *name*, defaulting to `<agent>-<workdir>`, **not** by which sandbox already
  holds the workspace. `--name` goes on both paths so the name `sandbox_exists` tests is the one
  `sbx run` uses, whatever sbx's default becomes. Existence is tested on the name, not the workspace.
- `--kit` is rejected on an existing sandbox, so only kits are conditional. Hence `set --` prepends
  them, then one `exec`. Don't use an array emptied on one path: empty `"${arr[@]}"` under `set -u`
  breaks bash 3.2 (macOS).
- Kits must be `git+<repo>#ref=master&dir=<kit>`. Other git syntaxes hit the OCI puller and fail. A kit
  edit only reaches new sandboxes once pushed.
- Kit prefixes need `kit.allowedSources`. It is shared, so never drop entries.
- `sbx` seeds `/home/agent/.gitconfig`; add no git-identity step. It skips credential helpers. The global
  `github` secret covers that.
