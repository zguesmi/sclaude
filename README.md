# sclaude

`sclaude` is a thin wrapper over `sbx run`. It launches Claude Code in the sandbox for the current
directory and applies this repo's kits when it creates that sandbox. `sclaude` is self-contained. It
fetches the kits from this repo's `master` over git, so a kit change takes effect on the next sandbox
created _after_ it is pushed.

| Kit                  | Adds                                                                     |
| -------------------- | ------------------------------------------------------------------------ |
| `statusline-kit`     | statusline: sandbox, cwd, branch, model, context %, rate limit           |
| `git-guardrails-kit` | `PreToolUse` hook blocking destructive git commands                      |
| `claude-config-kit`  | settings (recap off, TUI, opus, concise), global rules, plugins          |

## Install

You need `sbx` and `jq` on the host, `gh` for the last setting below, and git access to this repo.
sbx fetches the kits with the host's credentials, so a private repo works.

```shell
curl -fsSL https://raw.githubusercontent.com/zguesmi/sclaude/master/sclaude -o ~/.local/bin/sclaude
chmod +x ~/.local/bin/sclaude
```

Then run three host-wide `sbx` settings, once per machine. `sclaude` does not run them for you:

```shell
# Allow this GitHub account as a kit source.
sbx settings set kit.allowedSources '["docker.io/","github.com/zguesmi/"]'

# Paste images into Claude from the host clipboard.
sbx settings set clipboard.imagePaste true

# Provide a GitHub auth token to sbx sandboxes.
gh auth token | sbx secret set -g github
```

Check them with `sbx settings get ...` and `sbx secret ls`.

## Usage

The sandbox is named `claude-<dir>`, after the current directory. Arguments go to `sbx run` verbatim;
Claude's own go after `--`.

```shell
sclaude                      # claude here, creating the sandbox on first run
sclaude -- -r                # claude -r
sclaude --kit /path/to/kit   # extra kit, only when creating
sclaude /path/to/docs:ro     # extra read-only workspace
```

Kits apply at creation only; add one to a live sandbox with `sbx kit add <sandbox> <kit>`.

## Guardrails

Blocked: `push --force`/`-f`/`--force-with-lease`/`--force-if-includes`, `push --mirror/--delete/:branch`,
`reset --hard`, `clean -f`, `checkout -- <path>`, `restore <path>`, `switch --discard-changes`,
`branch -D`, `stash drop/clear`, `reflog expire`, `gc --prune`, `update-ref -d`,
`filter-branch`/`filter-repo`, `worktree remove --force`. Matching is textual on the whole command, so
`git log --grep 'reset --hard'` is blocked too.

The hook guards against accidents. It is not a security boundary. To turn it off:

```shell
sbx exec <sandbox> -- touch /home/agent/.claude/.git-guardrails-off
```

## Skills

`claude-config-kit` registers three marketplaces, `anthropics/claude-plugins-official`,
`juliusbrussee/caveman` and `blader/humanizer`, because a fresh sandbox knows none of them. It then
installs `mattpocock-skills`, `caveman` and `humanizer` with `claude plugin install` at creation.
To add a plugin, edit the two lists in the kit. The kit skips every step that is already done, and
each install is best-effort: a marketplace outage skips that plugin and the sandbox is still created.

The kit also writes two global rules, which Claude Code loads at startup. A project's own
`CLAUDE.md` still applies on top of them.

- `~/.claude/rules/behavior.md`: how Claude answers and writes.
- `~/.claude/rules/unslop.md`: pstack's `unslop` skill from `cursor/plugins`, fetched at creation,
  so its writing rules apply to docs, code comments and commit messages. Chat replies and files
  written for agents (`CLAUDE.md`, rule files, skills) are exempt, so they stay short. It costs about 600 tokens per request, cached.

The kit also installs Node.js (`nodejs-24`, about 100 MB). caveman's hooks need `node`, and with
them caveman starts every session in caveman mode. Type `stop caveman` to leave it.

`humanizer` stays an on-demand skill for editing long text. At about 8k tokens it is too large to
load in every session.

`superpowers` is not installed. Its session-start text tells Claude to invoke a skill whenever there
is "even a 1% chance" one applies, so Claude runs a skill check before every answer, simple
questions included. To use it in one sandbox anyway, run `claude plugin install
superpowers@claude-plugins-official` there.

Project-specific skills belong in the project's own `.claude/skills/<name>/SKILL.md`, committed with
its code: the workspace is bind-mounted, so the sandbox picks them up with nothing installed. Loose
host skills in `~/.claude/skills` reach the sandbox through sbx's own store. `sbx skills import`
copies them in, and the store is mounted read-only at `/home/agent/.claude/skills` in _every_
sandbox.
