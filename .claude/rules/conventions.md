# Conventions

Bash, `set -euo pipefail`. The kit list is explicit, not globbed.

Wrapper output borrows `sbx`'s glyphs (`→` step, `✓` result, `✗` failure) but prefixes a coral
`[sclaude]` tag flush left, so the two logs stay tellable apart in one scrollback. `log()` wraps the
message in grey; values inside it are `$WHITE` and return to `$GREY` after, so a line reads as a
shape before it reads as words. Everything goes to stderr and drops colour off a tty; a message
that wraps indents every line after the first by four spaces.
