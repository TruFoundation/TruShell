# Notes

Working notes: how this differs from the Rust version, what comes
next, and what Rove itself needed. Newest decisions are added at the end
of each list.

## Rove version

Written for **Rove 0.6.0**. Rove changes often: run `rove test` here before
moving to a newer one.

## Where it differs from the Rust version (at commit dac4a0c)

- **It runs what it parses.** TruShell's engine prints the parsed tree
  for most lines; this one runs variables, arithmetic, blocks, pipelines
  and redirects, as TruShell's README describes.
- **Blocks hold statements**, so `{ let a = 5; let b = 10; $a + $b }`
  from TruShell's README works (TruShell's parser only takes expressions
  in a block).
- **Paths are words.** `cd /tmp`, `./run.sh`, `~/notes` and `notes.txt`
  are one token each, so they parse as command arguments. `/` with spaces
  around it, or between numbers, still divides.
- **Backslashes in double quotes follow sh**: only `\\`, `\"`, `\$` and
  `` \` `` lose their backslash, so `printf "%s\n"` keeps its `\n`.
- **`>=` and `<=`** are tokens (TruShell's lexer names them but never
  makes them).
- **`$?`** is the last exit code. `$name` falls back to the environment.
- **Units** are worked out: sizes and times convert, mixing kinds is an
  error. TruShell parses units but doesn't define what they do.
- **Empty quoted words** (`''`) stay as words, as in sh.
- **The fallback stays.** A line that doesn't parse runs as an external
  command, as in TruShell, which plans to remove it (its TS-005).
- **Its own line editor** (`lineedit.rv`) instead of reedline: arrows,
  Emacs keys, history in `~/.trushell_history` (1000 lines, owner-only,
  as upstream), and Ctrl-R search. A line longer than the screen is
  drawn on one row, so it wraps badly; reedline handles that.
- **Job control works.** Upstream passes Ctrl-Z on to the program but
  then waits for it to end, which never happens. Here a stopped program
  becomes a job, and `&`, `jobs`, `fg` and `bg` work as in bash. Leaving
  with stopped jobs warns once (with `exit`), then ends them.
- **Plugins run in an interpreter** (`rove_packages/wat/`), not wasmtime,
  and only from `.wat` files. Same capability rule, input at offset 1024,
  32 KB input limit and error messages. A plugin that runs for more than
  10 million steps is stopped.
- **`run` may return a value or not.** TruShell asks wasmtime for
  `run: (i32, i32) -> i32`, but its own example plugins return nothing,
  so upstream refuses its own examples. Here both shapes run.
- **`env_logger` logs 256 zero bytes**, as it would upstream: it reads
  its key from offset 10, where nothing was written, and logs its whole
  256-byte buffer instead of the length `host_get_env` returns.
  `plugins/show_env.wat` is the working version.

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
- **Not tried yet:** a real agent doing real work with it, and macOS.

## Next steps, in order

0. Agent side: try it with real agents on real tasks, against their own
   shell tool; count turns and tokens. Then macOS, then an installer.

1. Binary `.wasm` plugins: a reader for the binary form, feeding the
   same interpreter.
2. Lines longer than the screen in the line editor.
3. TruShell's open issues that are about the language (control flow,
   functions, globbing), following its own decisions as they land.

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
