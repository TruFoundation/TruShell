# TruShell

The terminal for AI agents, and a shell for people, in one small program.
It is made in [Rove](https://github.com/rove-language/rove), and it is our
first product in it.

```sh
curl -fsSL https://raw.githubusercontent.com/TruFoundation/TruShell/main/install.sh | sh
~/.local/bin/trushell setup
```

The first line installs it on Linux or macOS. The second connects it to the
agents it finds on your computer: Claude Code, Codex, Gemini CLI, Cursor and
OpenCode. Start your agent again and it has a better terminal.
(Rather not pipe a script into your shell? [Here it is by hand](#install-by-hand).)

It is alpha: not finished, not a bash replacement, and not something to trust
with anything you can't afford to lose. Feedback is very welcome, especially
the unflattering kind.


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
  `type` answers it. (On macOS only when the question is left open on the
  last line, as most are.)
- **The folder and exported variables stay** from one line to the next.
- **Slips are caught.** Deleting your home folder or a repository's `.git`,
  or writing over a disk, is refused, and so is anything you list in
  `~/.trushell/never`. Keys and tokens it knows are hidden from the output.

The lines are bash, because that is what agents already write well.

### Connect an agent

`trushell setup` does it for the agents it knows, `trushell setup codex` for
just one, and `trushell setup --remove` takes it out again. It uses the
agent's own command where there is one (`claude mcp add`), and otherwise adds
one entry to its settings file. Nothing else in there changes.

Any other agent that speaks MCP takes this in its settings:

```json
{"mcpServers": {"trushell": {"command": "/path/to/trushell", "args": ["mcp"]}}}
```

Without MCP, any agent that has a shell can use `trushell do 'LINE'`:
`trushell teach >> AGENTS.md` adds the few words it needs. Lines with awkward
quotes can come in on the input: `trushell do -`.

The agent will ask you before it uses TruShell the first time, as with any
new tool.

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

## Status, plainly

- Alpha. Things break, and behaviour changes between commits without notice.
- Don't set it as your login shell.
- Don't run scripts you don't trust under it and assume it protects you.
  WASM plugins run inside a capability sandbox. The commands you type
  do not. They go out with your full privileges, same as in any other
  shell.
- Nobody outside the project has done a security review. We have already
  had one shell-injection bug in the fallback path (see below) and we
  assume there are more.
- We haven't measured the shell's speed. For agents we have a small table
  of how much shorter the output gets, above, and nothing else.
- We've tested the agent side with scripts, an MCP client, and by having an
  agent (Claude) run its commands through it while working on TruShell. We
  haven't measured whether agents finish more with it than without.
- CI tests it on Linux and macOS. It's written on Linux. Windows: no.


## What works today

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
  imports anything else fails to load. Examples: `examples/plugins/`.
- A terminal emulator core (cursor moves, clearing, scrolling). Nothing
  uses it yet.
- `trushell -c 'LINE'` runs one line and ends with its exit code.
- A [compatibility spec](POSIX_COMPATIBILITY_SPEC.md) with tests. It covers
  four behaviours, not "POSIX" as a whole.
- Ready-made programs for Linux and macOS, and Linux packages (.deb, .rpm).


## What doesn't work yet

- TruShell's own language has no `if`, `for`, `while` or functions, and no
  scope to speak of. Lines that use them go to bash. That's the biggest
  gap between us and a shell you can write scripts in.
- Running a script file: only lines typed, piped in or given with `-c`.
- Our goal is that scripts written for `/bin/sh` run, with a fallback
  when they don't. We are nowhere near "run any sh script". The
  compatibility spec is a start, not a finish, and bash-only features
  are a separate, larger problem.
- The commands you run are not sandboxed. Only plugins are.
- Binary `.wasm` plugins. Only the text form (`.wat`) runs, through the
  small interpreter in `src/rove_packages/wat/`. It knows the 32-bit
  integer instructions, blocks, loops, branches, calls and memory. The
  Rust version could run both forms.
- Lines longer than the screen are drawn badly while you type them.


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
(see TS-005 in [`trushell-issues.md`](trushell-issues.md)). It will
break some things when we do. That's fine, this is alpha.

<!-- VERIFY: "bitten us once already" and the mention in "Status, plainly"
     refer to a shell-injection fix in the fallback path, PR #55, which I
     found credited on an outside contributor's public profile. Confirm
     the PR before keeping the claim. -->

The full list of known problems, ugly parts and missing pieces is in
[`trushell-issues.md`](trushell-issues.md). We keep it up to date on
purpose. If you find something that isn't on it, that's a bug in the
list.


## Install by hand

The same as `install.sh` does, here for Linux on an ordinary PC. The other
files are `aarch64-linux`, `aarch64-macos` (Apple chips) and `x86_64-macos`.

    base=https://github.com/TruFoundation/TruShell/releases/latest/download
    curl -fLO $base/trushell-x86_64-linux.tar.gz
    curl -fLO $base/trushell-x86_64-linux.tar.gz.sha256
    sha256sum -c trushell-x86_64-linux.tar.gz.sha256    # on macOS: shasum -a 256 -c
    tar -xzf trushell-x86_64-linux.tar.gz trushell
    mkdir -p ~/.local/bin && mv trushell ~/.local/bin/
    ~/.local/bin/trushell setup

If `trushell` on its own isn't found, add this line to your shell's settings
(`~/.bashrc` or `~/.zshrc`) and open a new terminal; `install.sh` does it for
you:

    export PATH="$HOME/.local/bin:$PATH"

Each release also has a `.deb` and an `.rpm`. TruShell needs `bash` and `ps`,
and `git` for the list of changed files and for `undo`. To update, install it
again. To remove it: `trushell setup --remove`, then delete the program and
`~/.trushell`.


## Build it yourself

You need [Rove](https://github.com/rove-language/rove#install) 0.6.0, a C
compiler, bash, git and curl. The script below installs exactly the Rove we
build with; if `rove version` already says 0.6.0, skip that line and the one
after it.

    git clone https://github.com/TruFoundation/TruShell.git
    cd TruShell
    sh packaging/install_rove.sh
    export PATH="${ROVE_HOME:-$HOME/.rove}/bin:$PATH"
    rove build src/trushell.rv
    ./src/trushell

The program is one file. While hacking, `rove run src/trushell.rv` is quicker.

A session looks like this:

    trushell> let name = "Alice"
    trushell> let age = 30
    trushell> let next_year = $age + 1
    trushell> echo "Hello, $name! Next year you'll be $next_year."
    trushell> cat server.log | grep "ERROR" > errors.txt
    trushell> let sum = { let a = 5; let b = 10; $a + $b }
    trushell> 1mb + 512kb
    1536kb

Tests, from the top of the repository:

    rove test

Each file in `src/` has its own `test` blocks. `tests/sessions.rv` types
whole sessions into the shell, and `tests/agents.rv` uses it the way an
agent does, over MCP too.

Releases come out of CI: a new `VERSION` in `src/commands.rv`, with its words
in `CHANGELOG.md`, becomes one when it reaches `main`.

Please run `rove check` and `rove test` before sending anything.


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
| `tests/measure.sh` | the table above |
| `install.sh` | installs the newest release |
| `packaging/` | installing Rove, the packages and their check, releases |

[`docs/NOTES.md`](docs/NOTES.md) has the reasons behind the design, and
what comes next.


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


## Help wanted

There's plenty to do, and most of it is not glamorous.

- Read [`trushell-issues.md`](trushell-issues.md), pick something, and
  say so in the issue so two people don't do the same work.
- Try it, break it, and tell us how. A minimal reproducer with the
  commit you built from and your OS is worth more than a long essay.
- Tell us what you think of the design. What would stop you from ever
  using a shell like this? That's very useful to know.
- Review code. Very few people outside the project have looked at it,
  and it would help.

Bigger design questions (the permission model, the language semantics)
get discussed before they get written. Please don't send a 2000-line
patch for something we haven't talked about. It isn't a rule made to
annoy you. It's so we don't waste your weekend.

Read [`CONTRIBUTING.md`](CONTRIBUTING.md) and
[`NEW_CONTRIBUTOR_CHECKLIST.md`](NEW_CONTRIBUTOR_CHECKLIST.md) first.
Be decent to each other ([`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)).


## Project

- Bugs and questions: open an issue, or start a discussion.
- Security problems: don't file a public issue. See
  [`SECURITY.md`](SECURITY.md).
- How the project is run: [`GOVERNANCE.md`](GOVERNANCE.md)
- License: see [`LICENSE.md`](LICENSE.md)
- Maintained by TruFoundation.

It's alpha. It will eat your homework. Back it up.
