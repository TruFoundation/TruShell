# TruShell in Rove

A terminal made for AI agents, and a shell for people, in one small
program written in [Rove](https://github.com/rove-language/rove).

This folder is a second implementation of TruShell, beside the Rust one in
[`src/`](../src). It follows the same design and parser rules for the
interactive shell, and adds a side for automated agents, which is one
answer to TS-029 in [`trushell-issues.md`](../trushell-issues.md). Nothing
in the Rust build uses it.

It is alpha. Don't make it your login shell.

## For AI agents

An agent in a plain shell reads thousands of lines it doesn't need, hangs
on a server that never ends, and misses that `tests | tail` failed. With
TruShell the same command comes back like this:

```console
$ trushell do 'python3 -m pytest -v tests'
[run 1: FAILED with code 1, 0.8s]
...
tests/test_many.py::test_case_0 PASSED                                   [  0%]
[211 more like this, lines 9 to 219]
tests/test_many.py::test_case_212 PASSED                                 [ 53%]
tests/test_many.py::test_case_213 FAILED                                 [ 53%]
...
FAILED tests/test_many.py::test_case_213 - assert 213 != 213
```

- **Nothing blocks.** A command that takes long keeps running while the
  agent goes on; `wait`, `read` and `stop` find it by its number.
  `--until 'listening'` comes back the moment a server is ready.
- **Failures show.** The exit code comes first, in words. If an early part
  of a pipe failed, the report says so even when the line ended with 0.
- **Short, and never quietly.** Colours, progress bars and runs of "ok"
  lines go. Whatever is left out is marked with its line numbers, and
  `read` gets exactly those lines without running the command again.
- **Changed files are listed**, and `undo` puts them back.
- **Questions don't hang.** A command that asks something says so, and
  `type` answers it.
- **The folder and exported variables stay** from one line to the next.
- **Slips are caught.** Deleting your home folder or a repository's `.git`,
  or writing over a disk, is refused, and so is anything you list in
  `~/.trushell/never`. Keys and tokens it knows are hidden from the output.

The lines are bash, because that is what agents already write well.

### Connect an agent

Over MCP, for any agent that speaks it. In Claude Code:

```console
$ claude mcp add trushell -- /path/to/trushell mcp
```

Others take the same thing as JSON:

```json
{"mcpServers": {"trushell": {"command": "/path/to/trushell", "args": ["mcp"]}}}
```

Without MCP, any agent that has a shell can use `trushell do 'LINE'`:
`trushell teach >> AGENTS.md` adds the few words it needs.

### Watch it work

`trushell watch`, in a terminal of your own, shows what the agent runs,
live, with the files each command changed.

### How much shorter

Characters the agent has to read, from `tests/measure.sh` (plain bash is
cut at 30,000 characters, TruShell at its default of 8,000):

| Command | bash | TruShell |
| --- | ---: | ---: |
| `echo hello` | 6 | 22 |
| `git status` | 62 | 80 |
| `pytest -v`, 1 of 400 tests fails | 30,000 | 1,293 |
| the same tests again | 30,000 | 358 |
| `npm install express` | 463 | 439 |
| `git log` of a big repository | 30,000 | 8,779 |
| `grep -rn return` in it | 30,000 | 8,198 |
| `ls -laR` of two folders | 1,476 | 1,492 |

Tiny commands cost a little more, and long lists are shorter only because
the cut comes sooner. The big saving is in builds and tests. Each run also
takes about a tenth of a second more than plain bash.

### What to know before trusting it

- `undo` covers files in the folder's git repository (or the folder
  itself). Not files that `.gitignore` leaves out, files over 20 MB, other
  folders, or anything outside files, like a database. It needs `git`,
  and never touches the repository's own `.git`.
- Files aren't tracked in your home folder or `/tmp` themselves, which are
  too broad; reports say so.
- The checks on slips aren't a security wall. Run an agent you don't trust
  in a container.
- What commands print is kept in `~/.trushell` for 7 days, readable only
  by you, with secrets as they were.
- Tested on Linux. Written to work on macOS too, but not tried there.

## For people

Run `trushell` with no words for the interactive shell:

```console
$ rove run trushell.rv
Welcome to TruShell Native Engine
trushell ❯ let name = "Alice"
trushell ❯ let age = 30
trushell ❯ let next_year = $age + 1
trushell ❯ echo "Hello, $name! Next year you'll be $next_year."
Hello, Alice! Next year you'll be 31.
trushell ❯ cat server.log | grep "ERROR" > errors.txt
trushell ❯ let sum = { let a = 5; let b = 10; $a + $b }
trushell ❯ 1mb + 512kb
1536kb
```

## Build it

You need Rove 0.6.0 or later ([how to install it](https://github.com/rove-language/rove#install)),
a C compiler, bash and git. In this folder, `rove build trushell.rv` makes
one program file, `trushell`, that you can copy anywhere.

## What works in the interactive shell

- A prompt that runs programs found through your PATH, with quoted
  arguments kept whole, `cd` (home with no folder), and `exit`.
- Pipes (`a | b | c`, the output flowing as it's made) and redirects:
  `>`, `>>`, `<`, `2>`, `2>>` and `&>`.
- `let name = value`, then `$name` in commands and in double-quoted text.
  Environment variables read the same way, and `$?` is the last exit code.
- Whole-number arithmetic and comparisons, and numbers with units: sizes
  (`b`, `kb`, `mb`, `gb`, `tb`) and times (`ms`, `s`, `min`, `h`, `d`).
  `1mb + 512kb` is `1536kb`; mixing a size and a time is an error.
- `{ ... }` blocks that run their statements and give back the last value.
- Ctrl-C stops the program that is running, not the shell. Ctrl-D ends it.
- Job control: Ctrl-Z stops the program in front, a line ending in `&`
  runs in the background, and `jobs`, `fg` and `bg` work as in bash.
- Lines that need more run in bash and keep what they change: `&&`, `||`,
  `;`, `*.txt`, `$(date)`, `for`, `export`.
- Tab finishes the names of commands and files.
- A line editor: arrow keys, Home and End, the Emacs keys (Ctrl-A, Ctrl-E,
  Ctrl-K, Ctrl-U, Ctrl-W), history across sessions in
  `~/.trushell_history`, and Ctrl-R to search it.
- Startup files: `.bashrc`, `.profile` and friends are read, and lines
  that need bash or zsh (`export`, `alias`, `source`, `set -o`) are
  reported.
- Plugins: `plugin manifest FILE.json` reads and checks a manifest, and
  `plugin run FILE.wat [input]` runs a plugin. A plugin gets only the host
  functions its manifest asks for (`host_log`, `host_get_env`); one that
  imports anything else fails to load, as in TruShell.
- A terminal emulator core (cursor moves, clearing, scrolling), as in
  TruShell, with its tests.

## What doesn't work yet

- Binary `.wasm` plugins: only the text form (`.wat`) runs, through the
  small interpreter in `rove_packages/wat/`. It knows the 32-bit integer
  instructions, blocks, loops, branches, calls and memory.
- Control flow, functions, globbing and command substitution in TruShell's
  own language (bash does them, as above). TruShell's
  [issue list](../trushell-issues.md)
  describes them.

[NOTES.md](NOTES.md) lists where this rewrite differs from the Rust version,
and what comes next.

## Tests

```console
$ rove test
```

Each file's `test` blocks run, and `tests/sessions.rv` types whole
sessions into the shell, and `tests/agents.rv` uses it the way an agent
does, over MCP too. The sessions include the four behaviours in the
[POSIX compatibility spec](../POSIX_COMPATIBILITY_SPEC.md).

## The files

| File | What it does |
| --- | --- |
| `trushell.rv` | the interactive shell: the prompt, startup files, builtins, plugins |
| `commands.rv` | the words after `trushell`: `do`, `read`, `undo` and the rest |
| `mcp.rv` | the MCP server |
| `tools.rv` | the six things an agent can do, the same for both |
| `agent.rv` | waiting for a run, and the report on it |
| `runs.rv` | starting, following and stopping runs |
| `clean.rv` | making output short, and hiding secrets |
| `saves.rv` | which files a run changed, and undo |
| `guard.rv` | the slips it refuses |
| `watching.rv` | `trushell watch` |
| `sh.rv` | lines the interactive shell gives to bash |
| `complete.rv` | Tab |
| `lexer.rv` | turns a line into tokens |
| `parser.rv` | turns tokens into a tree |
| `run.rv` | runs the tree: variables, units, blocks, commands, pipes, redirects, jobs |
| `lineedit.rv` | the line editor and history |
| `words.rv` | splits a plain command line the way sh does |
| `dotfiles.rv` | reads other shells' startup files |
| `terminal.rv` | the terminal emulator core |
| `plugins.rv` | plugin manifests, and running plugins with their capabilities |
| `plugins/` | TruShell's example plugins, and three more (`greet`, `show_env`, `sneaky`) |
| `rove_packages/wat/` | a WebAssembly text interpreter, its own package |
| `tests/sessions.rv` | whole sessions of the interactive shell |
| `tests/agents.rv` | what an agent does |
| `tests/measure.sh` | the table above |

## License

Apache License 2.0, like the rest of TruShell: see [LICENSE.md](../LICENSE.md).
