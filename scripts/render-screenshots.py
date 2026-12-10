#!/usr/bin/env python3
"""Render Fruit Patch MOTD demo output into documentation images."""

import re
import shutil
import subprocess
import platform
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
MOTD = ROOT / "Ansible/files/motd/motd.sh"
ARTWORK = MOTD.parent / "artwork"
OUTPUT = ROOT / "screenshots"

BACKGROUND = "#202020"
FOREGROUND = "#eeeeee"
FONT_SIZE = 26
PADDING = 24

ANSI = {
    30: "#000000",
    31: "#e86671",
    32: "#75d875",
    33: "#efc675",
    34: "#6699df",
    35: "#d879d8",
    36: "#83d8e8",
    37: "#eeeeee",
    90: "#808080",
    91: "#ff6464",
    92: "#55ff55",
    93: "#ffff55",
    94: "#5599ff",
    95: "#ff55ff",
    96: "#55ffff",
    97: "#ffffff",
}

ESCAPE = re.compile(r"\x1b\[([0-9;]*)m")


def ansi256(n):
    """Convert an ANSI 256-color index to RGB."""
    if n < 8:
        return ANSI.get(n + 30, FOREGROUND)

    if n < 16:
        return ANSI.get(n + 82, FOREGROUND)

    if n < 232:
        n -= 16
        levels = [0, 95, 135, 175, 215, 255]
        return (
            levels[n // 36],
            levels[(n % 36) // 6],
            levels[n % 6],
        )

    gray = 8 + (n - 232) * 10
    return (gray, gray, gray)


def find_bash():
    if platform.system() == "Darwin" and shutil.which("brew"):
        prefix = subprocess.check_output(
            ["brew", "--prefix", "bash"], text=True
        ).strip()
        return str(Path(prefix) / "bin/bash")

    return shutil.which("bash") or "/bin/bash"


def find_font():
    candidates = [
        "/System/Library/Fonts/Menlo.ttc",
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
        "/usr/share/fonts/truetype/liberation2/LiberationMono-Regular.ttf",
    ]

    for path in candidates:
        if Path(path).exists():
            return ImageFont.truetype(path, FONT_SIZE)

    raise RuntimeError("No supported monospace font found.")


def render(host, font):
    output = subprocess.check_output(
        [find_bash(), str(MOTD), "--demo", host],
        text=True,
    )

    lines = output.splitlines()
    plain = [ESCAPE.sub("", line) for line in lines]

    # Validate the fixed-width terminal layout.
    for number, line in enumerate(plain, start=1):
        if len(line) != 80:
            raise ValueError(
                f"{host}: line {number} is {len(line)} columns, "
                "expected 80"
            )

    cell_width = round(font.getlength("M"))
    cell_height = FONT_SIZE + 8

    image = Image.new(
        "RGB",
        (
            80 * cell_width + PADDING * 2,
            len(lines) * cell_height + PADDING * 2,
        ),
        BACKGROUND,
    )

    draw = ImageDraw.Draw(image)
    color = FOREGROUND

    for row, line in enumerate(lines):
        column = 0
        position = 0

        for match in ESCAPE.finditer(line):
            for char in line[position:match.start()]:
                draw.text(
                    (
                        PADDING + column * cell_width,
                        PADDING + row * cell_height,
                    ),
                    char,
                    font=font,
                    fill=color,
                )
                column += 1

            codes = match.group(1).split(";")

            if codes[0] in ("", "0"):
                color = FOREGROUND
            elif codes[:2] == ["38", "5"]:
                color = ansi256(int(codes[2]))
            else:
                color = ANSI.get(int(codes[0]), color)

            position = match.end()

        for char in line[position:]:
            draw.text(
                (
                    PADDING + column * cell_width,
                    PADDING + row * cell_height,
                ),
                char,
                font=font,
                fill=color,
            )
            column += 1

    destination = OUTPUT / f"{host}.png"
    image.save(destination)
    print(f"Created {destination.name}")

    return image


def main():
    OUTPUT.mkdir(exist_ok=True)
    font = find_font()

    hosts = sorted(path.stem for path in ARTWORK.glob("*.txt"))
    images = [render(host, font) for host in hosts]

    # Combine every design into a two-column gallery.
    columns = 2
    rows = (len(images) + columns - 1) // columns
    width = max(image.width for image in images) + 20
    height = max(image.height for image in images) + 20

    gallery = Image.new(
        "RGB",
        (width * columns, height * rows),
        "#151515",
    )

    for index, image in enumerate(images):
        x = (index % columns) * width + 10
        y = (index // columns) * height + 10
        gallery.paste(image, (x, y))

    gallery.save(OUTPUT / "artwork-gallery.png")
    print("Created artwork-gallery.png")


if __name__ == "__main__":
    main()
