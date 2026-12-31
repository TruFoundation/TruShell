# Packaging notes

- `install_rove.sh`: installs the exact Rove that TruShell is built with.
  The version is written there and nowhere else.
- `build_deb.sh`: makes a `.deb` from a built `trushell`, with `dpkg-deb`.
- `build_rpm.sh`: makes an `.rpm`, with `fpm`.
- `version.sh`: reads TruShell's version from `src/commands.rv`.
- `acceptance_test.sh`: checks the `trushell` on PATH.

To build both packages:

```sh
sh packaging/install_rove.sh
rove build src/trushell.rv
packaging/build_deb.sh src/trushell
packaging/build_rpm.sh src/trushell
```

They land in `dist/`. The `.deb` installs `/usr/bin/trushell`, the `.rpm`
`/usr/local/bin/trushell`. Both need bash and ps at run time; `git` is
needed for the list of changed files and for `undo`.

## Acceptance test

It checks that `trushell` is on PATH, that `--version` prints a version, and
that `trushell -c 'echo packaging-smoke'` prints `packaging-smoke`. It looks
at the output, not just the exit status. To run it on a fresh build:

```sh
PATH="$PWD/src:$PATH" packaging/acceptance_test.sh
```

`ci.yml` runs it on every pull request, and `ci-packaging.yml` on the
installed packages.
