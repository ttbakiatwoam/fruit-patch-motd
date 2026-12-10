#!/usr/bin/env bash
# Fruit Patch MOTD - Isolated installation regression tests

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SANDBOX="$(mktemp -d)"

trap 'rm -rf -- "$SANDBOX"' EXIT

for shell in bash zsh; do

    echo "Testing $shell installation..."

    export HOME="$SANDBOX/$shell"
    export SHELL="/bin/$shell"
    unset ZDOTDIR

    mkdir -p "$HOME"

    if [[ "$shell" == "bash" ]]; then
        profile="$HOME/.profile"
    else
        profile="$HOME/.zprofile"
    fi

    printf '%s\n' '# Existing user configuration' > "$profile"

    # Install twice to verify idempotency.
    bash "$ROOT/install.sh"
    bash "$ROOT/install.sh"

    dest="$HOME/.local/share/fruit-patch-motd"

    test -x "$dest/motd.sh"
    test -f "$dest/artwork/fuji.txt"
    test -f "$dest/artwork/pomegranate.txt"

    # Ensure only one managed login block exists.
    test "$(grep -c '^# BEGIN FRUIT PATCH MOTD$' "$profile")" -eq 1

    # Verify that preexisting configuration is preserved.
    grep -Fxq '# Existing user configuration' "$profile"

    # Verify that custom artwork survives uninstallation.
    printf '%s\n' 'Custom artwork' > "$dest/artwork/custom.txt"
    printf '%s\n' 'Modified artwork' > "$dest/artwork/fuji.txt"

    bash "$ROOT/install.sh"
    grep -Fxq "Modified artwork" "$dest/artwork/fuji.txt"
    bash "$ROOT/uninstall.sh"
    bash "$ROOT/uninstall.sh"

    test ! -e "$dest/motd.sh"
    test ! -e "$dest/artwork/pomegranate.txt"

    test -f "$dest/artwork/custom.txt"
    test -f "$dest/artwork/fuji.txt"

    grep -Fxq '# Existing user configuration' "$profile"

    if grep -Fq '# BEGIN FRUIT PATCH MOTD' "$profile"; then
        echo "ERROR: Managed login block was not removed."
        exit 1
    fi

    echo "PASS: $shell installation and removal"
done

# Reject malformed markers without changing the existing file.
export HOME="$SANDBOX/malformed"
export SHELL=/bin/bash
mkdir -p "$HOME"
printf '%s\n' '# BEGIN FRUIT PATCH MOTD' 'keep me' > "$HOME/.profile"
cp "$HOME/.profile" "$HOME/original"
if bash "$ROOT/install.sh"; then
    echo "ERROR: Installer accepted malformed markers"
    exit 1
fi
if bash "$ROOT/uninstall.sh"; then
    echo "ERROR: Uninstaller accepted malformed markers"
    exit 1
fi
cmp "$HOME/.profile" "$HOME/original"

echo "PASS: All installation regression tests"
