---
paths:
  - "**/*-kit.yaml"
  - "**/*-kit.dockerfile"
  - "claude-config-kit/**/*"
  - "git-guardrails-kit/**/*"
  - "shell-prompt-kit/**/*"
  - "statusline-kit/**/*"
---

# Kits

Kit format, hook ordering, and the files several kits write to at once.

- Kits are v3 mixins: `<kit>/<kit>.yaml`, first line `# syntax=docker/sandbox-kit:3`. The `claude`
  workload is v3, and sbx refuses to mix v3 with v1/v2 kits. Spec:
  [SPEC-v3](https://github.com/docker/sandbox-kit-spec/blob/main/docs/spec/SPEC-v3.md).
- Validate fast with `docker buildx build . -f <kit>.yaml --output type=cacheonly`; run one locally with
  `sbx run claude --kit ./<kit> .` before pushing, since `sclaude` fetches kits from `master`.
- Setup is `lifecycle@1` `install` hooks. Install hooks run as root by default; set `user: "1000"`.
  Hook env is deny-by-default beyond `PATH`/`HOME`: list every var the hook or its children read in
  `env:`, proxy vars included, and open install-time egress with `network-policy@1` `install.allow`.
- No `<kit>.dockerfile`. A recipe makes sbx build an image with the host's `docker buildx`, and the
  default `docker` driver cannot export it (`OCI exporter is not supported`). Without one a kit is
  declaration-only and needs no build. Ship scripts inline as `lifecycle@1` `files:` with `mode: "0755"`;
  `${{ … }}` in the body expands at create, `$VAR` stays literal. Register them as `/bin/bash <path>`
  anyway. Dedup a re-registered hook on the script path, not the command string.
- The `claude` workload's install hook writes `~/.claude/settings.json` from scratch. A kit that merges
  into it declares `requires: ["claude"]`, which orders its hooks after the workload's.
- `~/.claude/settings.json` is shared by three kits: `jq` to a temp file in the same dir, then `mv`.
  Never overwrite. Hook kits append to `.hooks.<Event>` after dropping their own script's entry.
- Global rules go in `~/.claude/rules/*.md` as `lifecycle@1` `files:`. Not `agent-context`: sbx v0.54.0
  surfaces mixin `@2` guidance as a link Claude reads on demand
  ([docker/sbx-releases#878](https://github.com/docker/sbx-releases/issues/878)), and rejects `delivery:`.
- `/etc/sandbox-persistent.sh` is shared and sourced before every bash: append only. Never completion
  scripts — `COMP_WORDS`/`COMPREPLY` break every shell.
