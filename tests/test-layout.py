#!/usr/bin/env python3
"""Validate the live demo renderer without installing any Python packages."""
import os
import re
import subprocess
from pathlib import Path

root = Path(__file__).resolve().parents[1]
motd = root / "Ansible/files/motd/motd.sh"
ansi = re.compile(r"\x1b\[[0-9;]*m")
for artwork in sorted((motd.parent / "artwork").glob("*.txt")):
    host = artwork.stem
    env = dict(os.environ, FRUIT_PATCH_GROUP="PRIVATE OVERRIDE", FRUIT_PATCH_THEME="plum")
    output = subprocess.check_output(["bash", str(motd), "--demo", host], text=True, env=env)
    lines = ansi.sub("", output).splitlines()
    assert all(len(line) == 80 for line in lines), host
    assert "192.0.2.10" in output and "192.0.2.20" in output, host
    assert "PRIVATE OVERRIDE" not in output, host
    assert f"Welcome back, demo to {host}" in output, host
    print(f"PASS: {host} (80 columns)")
