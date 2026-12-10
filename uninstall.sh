#!/usr/bin/env bash
# Fruit Patch MOTD - Standalone uninstaller
# Copyright (c) 2026 At Two Am

set -euo pipefail

SOURCE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.local/share/fruit-patch-motd"
BEGIN_MARKER="# BEGIN FRUIT PATCH MOTD"
END_MARKER="# END FRUIT PATCH MOTD"

# Remove only the login block installed by Fruit Patch.
for profile in \
    "$HOME/.bash_profile" \
    "$HOME/.bash_login" \
    "$HOME/.profile" \
    "${ZDOTDIR:-$HOME}/.zprofile"
do
    [[ -f "$profile" ]] || continue

    if grep -Fxq "$BEGIN_MARKER" "$profile"; then

        if ! grep -Fxq "$END_MARKER" "$profile"; then
            echo "Incomplete managed block in $profile."
            echo "Manual review required."
            exit 1
        fi

        backup="$profile.fruit-patch-backup-$(date +%Y%m%dT%H%M%S)"
        cp -p "$profile" "$backup"

        temp="$(mktemp)"

        awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
            $0 == begin { skipping=1; next }
            $0 == end   { skipping=0; next }
            !skipping   { print }
        ' "$profile" > "$temp"

        cat "$temp" > "$profile"
        rm -f "$temp"

        echo "Removed MOTD configuration from $profile"
    fi
done

# Remove the installed engine.
rm -f "$DEST/motd.sh"

# Remove bundled artwork only if unchanged.
# Preserve modified and user-created artwork.
for artwork in "$SOURCE/Ansible/files/motd/artwork/"*.txt; do
    installed="$DEST/artwork/$(basename "$artwork")"

    if [[ -f "$installed" ]] && cmp -s "$artwork" "$installed"; then
        rm -f "$installed"
    fi
done

# Remove directories only when empty.
rmdir "$DEST/artwork" 2>/dev/null || true
rmdir "$DEST" 2>/dev/null || true

echo
echo "Fruit Patch MOTD uninstalled."
echo "Existing shell configuration and backups preserved."

if [[ -d "$DEST" ]]; then
    echo "Customized files remain in $DEST"
fi