---
paths:
  - "statusline-kit/**/*"
---

# Statusline

What `statusline-kit/statusline-kit.yaml` (the inline `files:` script) renders, and why each segment is shaped that
way.

Inside a sandbox (`IS_SANDBOX=1`) the line opens with an `[SBX]` badge in `$sbx_hue`. The sandbox name
is never shown. It is `claude-<dir>`, and `<dir>` is the workspace directory, which the line already
carries.

It never measures the terminal, so the two unbounded segments are capped instead: dir 32 (`.../`
prefix, whole components only), branch 32 (`...` suffix), both overridable with
`SBX_STATUSLINE_MAX_DIR` and `SBX_STATUSLINE_MAX_BRANCH`. Ellipses are ASCII, not `…`, so a cropped
name never reads as one character.

The caps are a guess about terminal width, so budget against the rest of the line before moving one:
the other segments and separators cost 70 columns together, which puts the worst case at 138, with
everything present, dir and branch both cropped at their cap.
