#!/bin/sh
# Install TruShell, or update it:
#
#     curl -fsSL https://raw.githubusercontent.com/TruFoundation/TruShell/main/install.sh | sh
#
# It downloads the newest release for this computer, checks it against its
# checksum, and puts one program, `trushell`, in ~/.local/bin. Nothing needs
# sudo. The README shows the same steps by hand.
#
#   TRUSHELL_BIN           where to put it, instead of ~/.local/bin
#   TRUSHELL_INSTALL_FROM  where the release files are, for a mirror
#
# To remove it: `trushell setup --remove`, then delete the program, and
# ~/.trushell, where it keeps what commands printed.

set -eu

say() { printf '%s\n' "$*"; }
fail() {
    printf 'Error: %s\n' "$1" >&2
    [ $# -lt 2 ] || printf '\n  Fix: %s\n' "$2" >&2
    exit 1
}
have() { command -v "$1" > /dev/null 2>&1; }

checksum() {
    if have sha256sum; then sha256sum "$1" | cut -d ' ' -f 1; else shasum -a 256 "$1" | cut -d ' ' -f 1; fi
}

# Make sure new terminals find it. Changes the shell's settings file only
# when they don't already.
add_to_path() {
    case ":$PATH:" in *":$bin:"*) return ;; esac
    case "${SHELL:-}" in
        */zsh) settings="${ZDOTDIR:-$HOME}/.zshrc" ;;
        */bash) if [ "$system" = Darwin ]; then settings="$HOME/.bash_profile"; else settings="$HOME/.bashrc"; fi ;;
        */fish)
            say "To find it by name, run: fish_add_path $bin"
            return ;;
        *) settings="$HOME/.profile" ;;
    esac
    line="export PATH=\"$bin:\$PATH\""
    if ! grep -qsxF "$line" "$settings"; then
        printf '\n# TruShell\n%s\n' "$line" >> "$settings"
        say "Added $bin to your PATH in $settings."
    fi
    say "This terminal doesn't know yet. Open a new one, or run:"
    say "  $line"
}

main() {
    have curl || fail "I need curl to download TruShell." "install curl, then run this again."
    from="${TRUSHELL_INSTALL_FROM:-https://github.com/TruFoundation/TruShell/releases/latest/download}"
    bin="${TRUSHELL_BIN:-$HOME/.local/bin}"

    system="$(uname -s)"
    case "$system" in
        Linux) os=linux ;;
        Darwin) os=macos ;;
        *) fail "TruShell doesn't run on $system." "on Windows, install WSL (https://learn.microsoft.com/windows/wsl/install) and run this inside it." ;;
    esac
    case "$(uname -m)" in
        x86_64 | amd64) chip=x86_64 ;;
        arm64 | aarch64) chip=aarch64 ;;
        *) fail "there's no ready-made TruShell for this kind of computer ($(uname -m))." "build it: https://github.com/TruFoundation/TruShell#build-it-yourself" ;;
    esac
    file="trushell-$chip-$os.tar.gz"

    work="$(mktemp -d)"
    trap 'rm -rf "$work"' EXIT
    curl -fsSL --retry 2 "$from/$file" -o "$work/$file" && curl -fsSL --retry 2 "$from/$file.sha256" -o "$work/$file.sha256" ||
        fail "I couldn't download $from/$file." "look at the connection, and run this again."
    [ "$(checksum "$work/$file")" = "$(cut -d ' ' -f 1 "$work/$file.sha256")" ] ||
        fail "the download is damaged: its checksum doesn't match." "run this again."
    tar -xzf "$work/$file" -C "$work" trushell
    version="$("$work/trushell" --version)" || fail "the trushell I got doesn't start on this computer."

    mkdir -p "$bin"
    # Moved, not copied: a trushell that's running keeps its old file.
    mv -f "$work/trushell" "$bin/trushell.new"
    mv -f "$bin/trushell.new" "$bin/trushell"
    say "Installed $version in $bin."
    have bash || say "It needs bash to run commands: install that too."
    have ps || say "It needs ps (the procps package) to follow commands: install that too."
    add_to_path
    say ""
    say "To make it the terminal of your AI agents (Claude Code, Codex, Gemini CLI, Cursor, OpenCode):"
    say "  $bin/trushell setup"
}

main
