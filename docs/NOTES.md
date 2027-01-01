# Notes

Working notes: how this differs from the Rust version it replaced, what
comes next, and what Rove itself needed. Newest decisions are added at the end
of each list.

## Rove version

Written for **Rove 0.6.0**. Rove changes often: to move to a newer
one, change the number in `packaging/install_rove.sh`, run that script, see
that `rove --version` says the new number, and then run `rove check` and
`rove test`.

## Where it differs from the Rust version

The Rust version was replaced in December 2026. Commit dac4a0c is the last
one before Rove came in.

- **It runs what it parses.** The Rust engine printed the parsed tree
  for most lines; this one runs variables, arithmetic, blocks, pipelines
  and redirects, as the README always described.
- **Blocks hold statements**, so `{ let a = 5; let b = 10; $a + $b }`
  from the README works (the Rust parser only took expressions in a
  block).
- **Paths are words.** `cd /tmp`, `./run.sh`, `~/notes` and `notes.txt`
  are one token each, so they parse as command arguments. `/` with spaces
  around it, or between numbers, still divides.
- **Backslashes in double quotes follow sh**: only `\\`, `\"`, `\$` and
  `` \` `` lose their backslash, so `printf "%s\n"` keeps its `\n`.
- **`>=` and `<=`** are tokens (the Rust lexer named them but never
  made them).
- **`$?`** is the last exit code. `$name` falls back to the environment.
- **Units** are worked out: sizes and times convert, mixing kinds is an
  error. The Rust version parsed units but didn't define what they do.
- **Empty quoted words** (`''`) stay as words, as in sh.
- **The fallback stays.** A line that doesn't parse runs as an external
  command, as before. We plan to remove that (TS-005).
- **Words stay whole.** `my-file` and `2026-12-31` are several tokens, and
  the parser joins the ones that touch. With quotes or a `$name` inside a
  word (`'x'y`, `$HOME/x`) it leaves the line to the splitter that works
  like sh, or to bash. In a block those still have to be quoted whole.
- **Its own line editor** (`lineedit.rv`) instead of reedline: arrows,
  Emacs keys, history in `~/.trushell_history` (1000 lines, owner-only,
  as before), and Ctrl-R search. A line longer than the screen is
  drawn on one row, so it wraps badly; reedline handles that.
- **Job control works.** The Rust version passed Ctrl-Z on to the program
  but then waited for it to end, which never happened. Here a stopped program
  becomes a job, and `&`, `jobs`, `fg` and `bg` work as in bash. Leaving
  with stopped jobs warns once (with `exit`), then ends them.
- **Plugins run in an interpreter** (`src/rove_packages/wat/`), not wasmtime,
  and only from `.wat` files. Same capability rule, input at offset 1024,
  32 KB input limit and error messages. A plugin that runs for more than
  10 million steps is stopped.
- **`run` may return a value or not.** The Rust version asked wasmtime
  for `run: (i32, i32) -> i32`, but its own example plugins return nothing,
  so it refused them. Here both shapes run.
- **`env_logger` logs 256 zero bytes**, as it would have in Rust: it reads
  its key from offset 10, where nothing was written, and logs its whole
  256-byte buffer instead of the length `host_get_env` returns.
  `examples/plugins/show_env.wat` is the working version.

## The agent side (2026-12-31)

- **Agents' lines go to bash**, not to TruShell's own language. Agents write
  bash without being taught, and a line that fails for its dialect costs a
  whole turn. TruShell keeps the session, the output and the files.
- **State is on disk** (`~/.trushell`), so the command line and the MCP
  server share it and a run outlives whoever started it.
- **MCP runs end when the agent disconnects**, so no server is left behind.
  Runs from `trushell do` stay until stopped.
- **Input is empty unless `can_type`.** With an open input, tools like `rg`
  read it instead of the folder, and wait for ever.
- **Only a run that was waited for to its end moves the session's folder and
  variables on.** One that ends later would move them under the agent.
- **Folding** covers only identical lines and known words of progress, never
  the output of `cat`, `grep`, `ls` and other readers.
- **Against TS-029's proposal:** this speaks MCP (JSON-RPC lines) instead of
  a protocol of its own, so agents that exist today can use it. It has
  timeouts, cancelling, stopping everything a run started, output limits
  with markers, and sessions. It has no sandbox, no `denied` event, no
  `plan`, no actor in a log, and stdout and stderr come together.
- **Not done, on purpose:** a hook that quietly sends an agent's own shell
  tool through TruShell. It should be tried with a real agent first.
- **Tried by an agent** on 2027-01-01: Claude ran its commands through
  `trushell do` while making 4.0.0. What came of it: `do -` for lines with
  awkward quotes, binary output no longer shown, and `setup`.
- **A call waits 50 seconds, not 60**, because Codex gives up after 60.
- **`setup` only adds the MCP server.** It doesn't touch AGENTS.md or
  CLAUDE.md, and it leaves settings files with comments in them alone.

## Next steps, in order

0. Agent side: real tasks with several agents, against their own shell
   tool; count turns and tokens.

1. Binary `.wasm` plugins: a reader for the binary form, feeding the
   same interpreter.
2. Lines longer than the screen in the line editor.
3. The open issues about the language (control flow, functions,
   globbing): see `trushell-issues.md`.

## What Rove needed

Writing this showed what Rove couldn't do for a command-line tool. Fixed
in Rove 0.2.0: changing folder, setting environment variables, pipelines
with redirects, background jobs, telling Ctrl-D from an empty line,
Ctrl-C reaching only the running program, dates and time zones.

Fixed in Rove 0.3.0: reading single keys (`system.read_key`), stopping
and resuming programs (`system.pipeline`'s `stopped`, `system.resume`,
`system.jobs`), and programs a test starts no longer running as tests.

Still to add to Rove, found here:

- The terminal's width, so the line editor can wrap long lines
  (`cli.width()` reads `COLUMNS`, which shells don't export).
- Setting a file's permissions (the history file uses `chmod`).
- A module's function can't use a record field unless the same check
  sees a caller pass that record, so job control lives in `run.rv`
  instead of a file of its own.
- A text like `"}"` must be written `"\}"`, even in a list of operators.
  It's the rule, but the mistake is easy to make in a parser.
