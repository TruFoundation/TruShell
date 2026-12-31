#!/bin/bash
# How many characters an AI agent has to read, with plain bash and with
# TruShell, for the same commands. Plain bash is what a program printed,
# cut at 30,000 characters (what coding agents commonly allow).
#
#   tests/measure.sh src/trushell FOLDER     FOLDER is a git repository to look around in
shell=$(realpath "$1") repo=$(realpath "$2")
work=$(mktemp -d); export TRUSHELL_HOME=$(mktemp -d); cd "$work" || exit 1
mkdir tests; python3 - <<'P'
with open("tests/test_many.py", "w") as f:
    f.write("import pytest\n")
    for i in range(400):
        f.write(f"def test_case_{i}():\n    assert {i} != {213 if i == 213 else -1}\n")
P
printf '%-34s %9s %9s\n' command bash trushell
both() { # name, folder, line
    a=$(cd "$2" && bash -c "$3" 2>&1 </dev/null | head -c 30000 | wc -m)
    b=$(cd "$2" && "$shell" do "$3" --session "s$RANDOM$RANDOM" 2>&1 | wc -m)
    printf '%-34s %9s %9s\n' "$1" "$a" "$b"
}
both "echo hello" "$work" "echo hello"
both "git status" "$repo" "git status"
both "pytest -v, 1 of 400 fails" "$work" "python3 -m pytest -v tests"
"$shell" do "python3 -m pytest -v tests" --session again >/dev/null
printf '%-34s %9s %9s\n' "the same tests again" "$(python3 -m pytest -v tests 2>&1 | head -c 30000 | wc -m)" "$("$shell" do "python3 -m pytest -v tests" --session again | wc -m)"
both "npm install, 60 packages" "$work" "rm -rf node_modules package*.json; npm init -y; npm install express"
both "git log of the repository" "$repo" "git log"
both "grep -rn 'return' in it" "$repo" "grep -rn return --include=*.rv ."
both "ls -laR of it" "$repo" "ls -laR docs tests"
rm -r "$work" "$TRUSHELL_HOME"
