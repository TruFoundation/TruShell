# What changed

Newest first. The release notes are made from this file.

## 4.0.0

TruShell is now written in [Rove](https://github.com/rove-language/rove), all
of it, and has a second job: being the terminal of AI agents.

**Get it** (Linux and macOS):

```sh
curl -fsSL https://raw.githubusercontent.com/TruFoundation/TruShell/main/install.sh | sh
~/.local/bin/trushell setup
```

The first line installs one program. The second connects it to the agents it
finds on your computer: Claude Code, Codex, Gemini CLI, Cursor and OpenCode.
`trushell setup --remove` takes it out again.

**What an agent gets**

- Commands that never block. A server keeps running while the agent goes on.
- Failures said first, in words, also when an early part of a pipe failed.
- Short output. What's left out is marked with its line numbers, and can be
  read without running the command again.
- A list of the files each command changed, and `undo`.
- The same folder and variables from one command to the next.
- `trushell watch`, for you: see what the agent runs, live.

**In the shell for people**: job control (Ctrl-Z, `&`, `fg`, `bg`), Tab
completion, history search with Ctrl-R, and lines with `&&`, `*.txt`, `for` or
`$(date)`, which go to bash.

**Gone**: plugins in the binary `.wasm` form. The text form, `.wat`, runs.

It is still alpha. On Linux the program needs nothing but bash and ps. We
have tested `trushell setup` with Claude Code, Codex, Gemini CLI and OpenCode
on Linux; for Cursor we only checked the settings file it writes.

Older versions are described on the
[Releases page](https://github.com/TruFoundation/TruShell/releases).
