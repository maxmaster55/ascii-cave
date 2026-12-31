"""The mouse pointer as ASCII art: every shape below is typed, in a tiny alphabet of 4 x 5 pixels.

    cursor.py OUT COLOURS_JSON     OUT: a theme's folder, or a .png with all shapes

Hot at the tip, then the accent. look.py runs it, with the colours. Needs xcursorgen.
"""
import json
import struct
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

out, colours_file = sys.argv[1:]
colour = json.loads(Path(colours_file).read_text())

SIDE = 28  # pixels of a picture at cursor size 16
SCALES = {16: 1, 32: 2, 48: 3}
WIDE, HIGH = 4, 5  # one letter

LETTERS = {
    letter: rows.split()
    for letter, rows in {
        "|": ".##. .##. .##. .##. ....",
        "!": ".##. .##. .##. .##. .##.",  # a | without a gap below it
        "\\": "##.. ##.. .##. ..## ..##",
        "/": "..## ..## .##. ##.. ##..",
        "-": ".... .... #### .... ....",
        "=": ".... #### .... #### ....",
        "_": ".... .... .... .... ####",
        "~": "#### .... .... .... ....",
        "+": ".... .##. #### .##. ....",
        "t": ".... .#.. ###. .#.. ....",  # a finer +
        "x": ".... #..# .##. .##. #..#",
        "*": ".... .##. #### #### .##.",
        ".": ".... .... .... .##. .##.",
        ":": ".... .##. .... .##. ....",
        "'": ".##. .##. .... .... ....",
        "^": ".... .##. #### #..# ....",
        "v": ".... #..# #### .##. ....",
        "<": "...# .##. ##.. .##. ...#",
        ">": "#... .##. ..## .##. #...",
        "[": ".### .#.. .#.. .#.. .###",
        "]": "###. ..#. ..#. ..#. ###.",
        "(": "..## .##. .#.. .##. ..##",
        ")": "##.. .##. ..#. .##. ##..",
        "?": "###. ...# .##. .... .##.",
        "o": ".... .##. #..# .##. ....",
        "#": "#### #### #### #### ####",
    }.items()
}

ARROW = r"""
|\
| \
|  \
|/~~"""
POINT = r"""
 |
 ||
\|||
\  |
 \_/"""
OPEN = r"""
 ||
\|||
\  |
 \_/"""
FIST = r"""
 ___
\|||
\  |
 \_/"""
UP = r"""
 ^
/|\
 |
 |"""
SPINNER = r"""
/~\
| |
\_/"""
AROUND = [(0, 0), (1, 0), (2, 0), (2, 1), (2, 2), (1, 2), (0, 2), (0, 1)]  # its letters, clockwise


def drawn(art, hot=None, at=None, inks=()):
    """The pixels of a typed shape as rows of colours, and its hot spot. `at` is the place of its corner; without
    one it stands in the middle, and so does the hot spot. `inks` gives letters, or places, their own colour."""
    rows, inks = art.strip("\n").split("\n"), dict(inks)
    x0, y0 = at or ((SIDE - WIDE * max(map(len, rows))) // 2, (SIDE - HIGH * len(rows)) // 2)
    hot = hot or (SIDE // 2, SIDE // 2)
    picture = [[None] * SIDE for _ in range(SIDE)]
    for row, letters in enumerate(rows):
        for column, letter in enumerate(letters):
            for y, line in enumerate(LETTERS.get(letter, ())):
                for x, mark in enumerate(line):
                    if mark == "#":
                        px, py = x0 + column * WIDE + x, y0 + row * HIGH + y
                        near = (px - hot[0]) ** 2 + (py - hot[1]) ** 2 < 49
                        picture[py][px] = inks.get((column, row)) or inks.get(letter) or colour["lit" if near else "accent"]
    return edged(picture), hot


def edged(picture):
    """With a dark edge around the letters, and dark ground wherever they enclose something."""
    inside = lambda x, y: 0 <= x < SIDE and 0 <= y < SIDE
    around = lambda x, y: [(x + dx, y + dy) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if inside(x + dx, y + dy)]
    wall = {(x, y) for y in range(SIDE) for x in range(SIDE) if any(picture[b][a] for a, b in around(x, y))}
    outside, todo = set(), [(x, y) for x in range(SIDE) for y in range(SIDE) if x in (0, SIDE - 1) or y in (0, SIDE - 1)]
    while todo:
        x, y = todo.pop()
        if inside(x, y) and (x, y) not in wall and (x, y) not in outside:
            outside.add((x, y))
            todo += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    return [[ink or (None if (x, y) in outside else colour["edge"]) for x, ink in enumerate(row)] for y, row in enumerate(picture)]


arrow = lambda mark="", ink=None: drawn(ARROW + (f" {mark}" if mark else ""), (1, 1), (1, 1), {(5, 3): ink})
red = {letter: colour["red"] for letter in LETTERS}


def spinner(step):
    glow = [colour["lit"], colour["accent"], colour["shade"]] + [colour["idle"]] * 5
    return drawn(SPINNER, inks={place: glow[(step - i) % 8] for i, place in enumerate(AROUND)})


SHAPES = {  # more than one picture: it moves
    "left_ptr": [arrow()],
    "right_ptr": [drawn("  /|\n / |\n/  |\n~~\\|", (22, 1), (9, 1))],
    "question_arrow": [arrow("?", colour["blue"])],
    "context-menu": [arrow("=", colour["lit"])],
    "copy": [arrow("t", colour["green"])],
    "link": [arrow(">", colour["blue"])],
    "left_ptr_watch": [arrow(mark, colour["lit"]) for mark in "|/-\\"],
    "wait": [spinner(step) for step in range(8)],
    "hand2": [drawn(POINT, (8, 1), (3, 1))],
    "hand1": [drawn(OPEN)],
    "grabbing": [drawn(FIST)],
    "xterm": [drawn("-|-\n |\n |\n-|-")],
    "vertical-text": [drawn("|---|")],
    "move": [drawn("  ^\n  :\n<-+->\n  :\n  v")],
    "all-scroll": [drawn("  ^\n< + >\n  v")],
    "sb_h_double_arrow": [drawn("<--->")],
    "sb_v_double_arrow": [drawn("^\n|\n|\nv")],
    "bd_double_arrow": [drawn("+-\n|\\\n  \\|\n  -+")],
    "fd_double_arrow": [drawn("  -+\n  /|\n|/\n+-")],
    "center_ptr": [drawn(UP, (14, 5))],
    "sb_up_arrow": [drawn(UP, (14, 5))],
    "sb_down_arrow": [drawn(" |\n |\n\\|/\n v", (14, 22))],
    "sb_left_arrow": [drawn(" /\n<---\n \\", (6, 13))],
    "sb_right_arrow": [drawn("  \\\n--->\n  /", (21, 13))],
    "crosshair": [drawn("  |\n- . -\n  |")],
    "cross": [drawn("  !\n--+--\n  !")],
    "plus": [drawn("[+]")],
    "dotbox": [drawn("[o]")],
    "crossed_circle": [drawn("/~~\\\n|\\ |\n| \\|\n\\__/", inks=red)],
    "X_cursor": [drawn("\\ /\n x\n/ \\", inks=red)],
    "zoom-in": [drawn("/~\\\n|+|\n\\_/\n   \\", (8, 9), (2, 2))],
    "zoom-out": [drawn("/~\\\n|-|\n\\_/\n   \\", (8, 9), (2, 2))],
    "pencil": [drawn("  //\n //\n//\n.", (7, 23))],
}
ALSO = {  # at a window's edge the arrows show both ways, as in most themes
    "sb_h_double_arrow": ["left_side", "right_side"],
    "sb_v_double_arrow": ["top_side", "bottom_side"],
    "bd_double_arrow": ["top_left_corner", "bottom_right_corner"],
    "fd_double_arrow": ["top_right_corner", "bottom_left_corner"],
}
links = {name: target for target, names in ALSO.items() for name in names} | json.loads(Path(__file__).with_name("cursor-names.json").read_text())
STEP_MS = 125


def write_png(path, lines):
    """lines: the picture's rows as RGBA bytes."""
    chunk = lambda tag, data: struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))
    head = struct.pack(">IIBBBBB", len(lines[0]) // 4, len(lines), 8, 6, 0, 0, 0)
    pixels = zlib.compress(b"".join(b"\0" + line for line in lines), 9)
    Path(path).write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", head) + chunk(b"IDAT", pixels) + chunk(b"IEND", b""))


def scanlines(picture, scale, ground=b"\0\0\0\0"):
    pixel = lambda ink: bytes.fromhex(ink[1:]) + b"\xff" if ink else ground
    return [line for row in picture for line in [b"".join(pixel(ink) * scale for ink in row)] * scale]


if out.endswith(".png"):
    pictures = [picture for steps in SHAPES.values() for picture, _ in steps]
    pictures += [[[None] * SIDE] * SIDE] * (-len(pictures) % 11)
    rows = [pictures[i : i + 11] for i in range(0, len(pictures), 11)]
    grounds = [bytes.fromhex(shade[1:]) + b"\xff" for shade in (colour["edge"], "#e9e6df")]
    write_png(out, [b"".join(parts) for g in grounds for row in rows for parts in zip(*(scanlines(p, 4, g) for p in row))])
    sys.exit()

cursors = Path(out) / "cursors"
cursors.mkdir(parents=True)
with tempfile.TemporaryDirectory() as work:
    for name, steps in SHAPES.items():
        config = ""
        for size, scale in SCALES.items():
            for i, (picture, (x, y)) in enumerate(steps):
                write_png(f"{work}/{name}-{size}-{i}.png", scanlines(picture, scale))
                config += f"{size} {x * scale} {y * scale} {work}/{name}-{size}-{i}.png" + (f" {STEP_MS}\n" if len(steps) > 1 else "\n")
        subprocess.run(["xcursorgen", "-", cursors / name], input=config.encode(), check=True)
for name, target in links.items():
    (cursors / name).symlink_to(target)
missing = [name for name in links if not (cursors / name).exists()]
assert not missing, f"no such cursor: {missing}"
(Path(out) / "index.theme").write_text(f"[Icon Theme]\nName={colour['name']}\n")
