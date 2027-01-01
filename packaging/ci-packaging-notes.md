# Packaging notes

- `install_rove.sh`: installs the exact Rove that TruShell is built with.
  The version is written there and nowhere else.
- `build_deb.sh`: makes a `.deb` from a built `trushell`, with `dpkg-deb`.
- `build_rpm.sh`: makes an `.rpm`, with `fpm`.
- `changes.sh`: what `CHANGELOG.md` says about one version, for its release.
- `version.sh`: reads TruShell's version from `src/commands.rv`.
- `acceptance_test.sh`: checks the `trushell` on PATH.

To build both packages (the `.rpm` needs fpm and rpmbuild: on Ubuntu,
`sudo apt-get install ruby ruby-dev build-essential rpm`, then
`sudo gem install fpm`):

```sh
sh packaging/install_rove.sh
export PATH="${ROVE_HOME:-$HOME/.rove}/bin:$PATH"
rove build src/trushell.rv
bash packaging/build_deb.sh src/trushell
bash packaging/build_rpm.sh src/trushell
```

They land in `dist/`. The `.deb` installs `/usr/bin/trushell`, the `.rpm`
`/usr/local/bin/trushell`. Both need bash and ps at run time; `git` is
needed for the list of changed files and for `undo`.

## Acceptance test

It checks that `trushell` is on PATH, that `--version` prints a version, and
that `trushell -c 'echo packaging-smoke'` prints `packaging-smoke`. It looks
at the output, not just the exit status. To run it on a fresh build:

```sh
PATH="$PWD/src:$PATH" bash packaging/acceptance_test.sh
```

`ci.yml` runs it on every pull request, and `ci-packaging.yml` on the
installed packages.

## Making a release

Change `VERSION` in `src/commands.rv` and write a `## VERSION` part in
`CHANGELOG.md`. The pull request builds and tries every file. When it is
merged, `release.yml` builds them again from `main`, runs the tests on all
four kinds of computer, and makes the tag and the release. If one of them
fails, nothing is released.
