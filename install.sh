#!/usr/bin/env bash
# Fruit Patch MOTD - Standalone installer
# Copyright (c) 2026 At Two Am

set -euo pipefail

SOURCE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.local/share/fruit-patch-motd"
BEGIN_MARKER="# BEGIN FRUIT PATCH MOTD"
END_MARKER="# END FRUIT PATCH MOTD"

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "Production installation requires Linux."
    exit 1
fi

if (( BASH_VERSINFO[0] < 4 )); then
    echo "Bash 4 or newer is required."
    exit 1
fi

# Determine the user's login shell.
login_shell="${SHELL:-}"
case "${login_shell##*/}" in
    bash)
        PROFILE="$HOME/.profile"

        for candidate in \
            "$HOME/.bash_profile" \
            "$HOME/.bash_login" \
            "$HOME/.profile"
        do
            if [[ -f "$candidate" ]]; then
                PROFILE="$candidate"
                break
            fi
        done
        ;;

    zsh)
        PROFILE="${ZDOTDIR:-$HOME}/.zprofile"
        ;;

    *)
        echo "Supported login shells: Bash and Zsh."
        exit 1
        ;;
esac

# Check that the installer was launched from the repository.
if [[ ! -f "$SOURCE/Ansible/files/motd/motd.sh" ]]; then
    echo "MOTD source files not found."
    exit 1
fi

# Refuse mismatched or nested markers rather than damaging user configuration.
check_markers() {
    awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
        $0 == begin { if (inside) bad=1; inside=1; count++ }
        $0 == end { if (!inside) bad=1; inside=0 }
        END { exit (bad || inside || count > 1) }
    ' "$1"
}

if [[ -f "$PROFILE" ]] && ! check_markers "$PROFILE"; then
    echo "Malformed managed block in $PROFILE; manual review required." >&2
    exit 1
fi

# Install the engine and bundled artwork.
mkdir -p "$DEST/artwork"

install -m 755 \
    "$SOURCE/Ansible/files/motd/motd.sh" \
    "$DEST/motd.sh"

for artwork in "$SOURCE/Ansible/files/motd/artwork/"*.txt; do
    installed="$DEST/artwork/$(basename "$artwork")"
    if [[ ! -e "$installed" && ! -L "$installed" ]]; then
        install -m 644 "$artwork" "$installed"
    fi
done

mkdir -p "$(dirname "$PROFILE")"
touch "$PROFILE"

# Preserve existing configuration and avoid duplicate entries.
if ! grep -Fxq "$BEGIN_MARKER" "$PROFILE"; then

    backup="$(mktemp "$PROFILE.fruit-patch-backup-$(date +%Y%m%dT%H%M%S).XXXXXX")"
    cp -p "$PROFILE" "$backup"

    cat >> "$PROFILE" <<'EOF'

# BEGIN FRUIT PATCH MOTD
case "$-" in
    *i*)
        if [ -n "${SSH_TTY:-}" ] &&
           [ -z "${FRUIT_PATCH_MOTD_SHOWN:-}" ] &&
           [ -x "$HOME/.local/share/fruit-patch-motd/motd.sh" ]; then

            export FRUIT_PATCH_MOTD_SHOWN=1
            bash "$HOME/.local/share/fruit-patch-motd/motd.sh"
        fi
        ;;
esac
# END FRUIT PATCH MOTD
EOF

fi

# FIGlet is optional; the MOTD falls back to plain text.
if ! command -v figlet >/dev/null 2>&1; then
    echo "Optional dependency: figlet"
    echo "Ubuntu/Debian: sudo apt install figlet"
fi

echo
echo "Fruit Patch MOTD installed successfully."
echo "Location: $DEST"
echo "Login profile: $PROFILE"
echo
echo "Reconnect via SSH to display your MOTD."
echo "Support: https://buymeacoffee.com/attwoam"
