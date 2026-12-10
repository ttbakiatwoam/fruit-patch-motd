# Customization

The displayed hostname always comes from the machine. Select the artwork and colors independently with environment variables.

| Variable | Purpose |
| --- | --- |
| `FRUIT_PATCH_THEME` | Bundled artwork and color profile |
| `FRUIT_PATCH_GROUP` | Infrastructure group |
| `FRUIT_PATCH_ROLE` | Server role |
| `FRUIT_PATCH_AI` | Set to `true` to display NVIDIA and inference statistics |

For a server named anything you like, put these exports in your login profile before the managed Fruit Patch block:

```bash
export FRUIT_PATCH_THEME=plum
export FRUIT_PATCH_GROUP=Virtualization
export FRUIT_PATCH_ROLE=Hypervisor
export FRUIT_PATCH_AI=false
```

Available themes: apple, fuji, gala, tomato, roma, brandywine, orange, navel, tangerine, drupe, peach, plum, pomegranate, and diogenes.

Custom artwork can be added as plain ASCII files in the artwork directory (20 columns per line). Use a filename such as `custom.txt` and select it with `FRUIT_PATCH_THEME=custom`. Unknown themes use the default cyan palette. No embedded terminal escape sequences.

- Standalone: `~/.local/share/fruit-patch-motd/artwork/`
- Ansible: `/usr/local/share/fruit-patch/motd/artwork/`

Preview bundled artwork:

```bash
bash Ansible/files/motd/motd.sh --demo fuji
```

Demo mode intentionally ignores profile overrides and displays fictional data. Long FIGlet titles may wrap; this is an intentional limitation of the fixed-width frame.
