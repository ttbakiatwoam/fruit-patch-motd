# Screenshot Generation

Documentation images are generated directly from the MOTD engine using demo mode.

## Dependencies

- Bash 4 or newer
- FIGlet
- Python 3
- Pillow
- A supported monospace font

## Generate Screenshots

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt
.venv/bin/python scripts/render-screenshots.py
```

The renderer generates individual PNG images for every bundled artwork and a combined gallery.

## Validation

Every rendered MOTD line is checked against the 80-column layout.

## Privacy

Demo mode uses fictional system statistics and RFC 5737 documentation IP addresses.

## Known Limitations

- Long hostnames may wrap within the FIGlet title area.
- Rendered ANSI colors may differ from individual terminal profiles.
- AI statistics can increase the height of the MOTD.
