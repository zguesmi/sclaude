# Conventions

Scripts are Bash with `set -euo pipefail`. List each kit by name in the kit list; do not glob.

Wrapper output borrows `sbx`'s glyphs (`→` step, `✓` result, `✗` failure) but prefixes a coral
`[sclaude]` tag flush left, so the two logs stay tellable apart in one scrollback. `log()` wraps the
message in grey; values inside it are `$WHITE` and return to `$GREY` after, so the eye separates
fixed text from values. Everything goes to stderr and drops colour off a tty; a message
that wraps indents every line after the first by four spaces.
