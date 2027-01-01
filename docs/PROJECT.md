# About the project

Where TruShell comes from, where it is heading, and what each file does. To
install and use it, see the [README](../README.md).

## Where it came from

TruShell did not start as a shell in the strict sense. It began as a
Python program, a "productivity shell" with todos, jokes, world clocks
and a CSV viewer. Version 2 threw the engine out and rewrote it in
Rust. In July and August 2026 we ran a sprint (v3) to turn it into what
it is trying to be now: a Linux- and POSIX-compatible shell with a
terminal core and sandboxed WASM extensions. In December 2026 we moved the
whole thing to Rove, and gave it a side for AI agents. The Rust code is in
the git history.

That history is why there are odd leftovers lying around: task-management
ideas in the old roadmap, a few repository topics, possibly some old
package pages. We know. They're on the cleanup list.


## Something we know is wrong

If a line doesn't parse as a TruShell expression, we hand it to the
system as an external command. It sounds friendly and it's a bad idea: a
typo in a TruShell line can turn into a PATH lookup, what a line means
depends on what happens to be installed on the machine, and this is
exactly the kind of path where injection bugs live. It has bitten us once
already. We plan to remove the fallback, or at least make it explicit
(see TS-005 in [`trushell-issues.md`](../trushell-issues.md)). It will
break some things when we do. That's fine, this is alpha.

The full list of known problems, ugly parts and missing pieces is in
[`trushell-issues.md`](../trushell-issues.md). We keep it up to date on
purpose. If you find something that isn't on it, that's a bug in the
list.


## Where we're heading

The goals we set for, in our own words at the time:

1. Scripts that work with `/bin/sh` should work here too, with a fallback
   when they don't.
2. Processes handled correctly: job control, signals, pipelines.
3. A small, fast core. Optional features load only when needed.
4. Safe by default: extensions run in a sandbox that limits what they
   can do.

Ideas we'd like to try after that. None of these are built, and some may
turn out worse than they sound:

- Extending the permission model from plugins to the commands you run,
  with a way to preview destructive actions and a record of who ran what.
- Data with types: lists and records through a pipeline instead of
  guessing at columns in text.
- Running old bash scripts inside a sandbox so nobody has to rewrite
  them to try this.


## Not doing

- Bug-for-bug bash compatibility. We want to run sh scripts and
  eventually bash ones (through a bridge), not become bash.
- A task manager or time tracker inside the shell. It's a Python-era
  idea and we lean towards moving it out of core (TS-003).
- Windows support, for now.


## The files

| File | What it does |
| --- | --- |
| `src/trushell.rv` | the interactive shell: the prompt, startup files, builtins, plugins |
| `src/commands.rv` | the words after `trushell`: `do`, `read`, `undo` and the rest |
| `src/setup.rv` | `trushell setup` |
| `src/mcp.rv` | the MCP server |
| `src/tools.rv` | the six things an agent can do, the same for both |
| `src/agent.rv` | waiting for a run, and the report on it |
| `src/runs.rv` | starting, following and stopping runs |
| `src/clean.rv` | making output short, and hiding secrets |
| `src/saves.rv` | which files a run changed, and undo |
| `src/guard.rv` | the slips it refuses |
| `src/watching.rv` | `trushell watch` |
| `src/sh.rv` | lines the interactive shell gives to bash |
| `src/complete.rv` | Tab |
| `src/lexer.rv` | turns a line into tokens |
| `src/parser.rv` | turns tokens into a tree |
| `src/run.rv` | runs the tree: variables, units, blocks, commands, pipes, redirects, jobs |
| `src/lineedit.rv` | the line editor and history |
| `src/words.rv` | splits a plain command line the way sh does |
| `src/dotfiles.rv` | reads other shells' startup files |
| `src/terminal.rv` | the terminal emulator core |
| `src/plugins.rv` | plugin manifests, and running plugins with their capabilities |
| `examples/plugins/` | example plugins |
| `src/rove_packages/wat/` | a WebAssembly text interpreter, its own package |
| `tests/sessions.rv` | whole sessions of the interactive shell |
| `tests/agents.rv` | what an agent does |
| `tests/measure.sh` | the [table in the README](../README.md#how-much-shorter) |
| `install.sh` | installs the newest release |
| `packaging/` | installing Rove, the packages and their check, releases |

[`NOTES.md`](NOTES.md) has the reasons behind the design, and
what comes next.
