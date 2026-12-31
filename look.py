"""cave look [colour]: gives the whole desktop one accent colour, at once.

The colour is a name from look.json (ember, green, ice, pink) or any "#rrggbb"; without one, the
chosen one again. It renders the files in apps/ with the colours, builds the mouse pointer, and
tells the running apps. An edit to look.json or apps/ only needs `cave look`.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import zlib
from pathlib import Path

CAVE = Path(os.environ["CAVE_HOME"])
home = Path.home()
state = Path(os.environ.get("XDG_STATE_HOME") or home / ".local/state") / "cave"
icons = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share") / "icons"

look = json.loads((CAVE / "look.json").read_text())
prefs_file = state / "state.json"  # the shell's, see shell/Prefs.qml


def mix(a, b, share):
    """share of colour b mixed into colour a, both "#rrggbb"."""
    channel = lambda colour, i: int(colour[1 + 2 * i : 3 + 2 * i], 16)
    return "#" + "".join(f"{int(channel(a, i) * (1 - share) + channel(b, i) * share + 0.5):02x}" for i in range(3))


def contrast(a, b):
    def light(colour):
        parts = [int(colour[i : i + 2], 16) / 255 for i in (1, 3, 5)]
        r, g, b = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in parts]
        return 0.2126 * r + 0.7152 * g + 0.0722 * b

    high, low = sorted((light(a), light(b)), reverse=True)
    return (high + 0.05) / (low + 0.05)


def colours_for(accent):
    white, own = look["cave"]["white"], look["accents"]
    base = look["colours"]
    magenta = mix(own["pink"], own["ice"], 0.4)  # pink alone is too close to the red
    brighten = lambda colour: mix(colour, white, 0.4)  # the terminal's bright forms
    return base | {
        "accent": accent,
        "white": white,
        "green": own["green"],
        "ice": own["ice"],
        "magenta": magenta,
        "aqua": look["cave"]["teal"][2],
        "brightRed": brighten(base["warn"]),
        "brightGreen": brighten(own["green"]),
        "brightBlue": brighten(own["ice"]),
        "brightMagenta": brighten(magenta),
    }


def pointer(c):
    """The colours of cursor.py, and whether it holds still."""
    return {
        "still": still,
        "name": c["cursor"],
        "lit": mix(c["accent"], c["white"], 0.7),
        "accent": c["accent"],
        "shade": mix(c["accent"], c["ground"], 0.35),
        "edge": c["ground"],
        "idle": c["line"],
        "red": c["warn"],
        "green": c["green"],
        "blue": c["ice"],
    }


def saving():
    """Whether the power saver profile is on."""
    ask = ["busctl", "--system", "get-property", "net.hadess.PowerProfiles", "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles", "ActiveProfile"]
    try:
        return "power-saver" in subprocess.run(ask, capture_output=True, text=True, timeout=2).stdout
    except (OSError, subprocess.TimeoutExpired):
        return False


def quiet(*command):
    subprocess.run(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


try:
    prefs = json.loads(prefs_file.read_text())
except (OSError, ValueError):
    prefs = {}
still = not prefs.get("moving", True) or saving()
wanted = sys.argv[1] if len(sys.argv) > 1 else prefs.get("accent", "ember")
if wanted not in look["accents"] and not re.fullmatch("#[0-9a-fA-F]{6}", wanted):
    if len(sys.argv) > 1:
        sys.exit(f'cave look: "{wanted}" is not a colour. Use {", ".join(look["accents"])} or for example "#ff8800".')
    wanted = "ember"
accent = look["accents"].get(wanted, wanted).lower()
while contrast(accent, look["colours"]["ground"]) < 4.5:  # too dark to read
    accent = mix(accent, look["cave"]["white"], 0.1)
if wanted not in look["accents"]:
    wanted = accent

# Render into a new folder, then point `look` at it in one step
c = colours_for(accent)
# Programs load a pointer again only under a new name, so it carries the colour and the drawing's checksum
c["cursor"] = f"cave-{accent[1:]}-{zlib.crc32((CAVE / 'cursor.py').read_bytes()):08x}{'-still' if still else ''}"
state.mkdir(parents=True, exist_ok=True)
folder = state / f"look-{accent[1:]}-{os.getpid()}"
folder.mkdir()
for template in (CAVE / "apps").glob("*.*"):
    text = template.read_text().replace("@decode@", (CAVE / "decode.glsl").read_text())
    text = text.replace("@cursor@", c["cursor"])
    text = re.sub("@([a-zA-Z]+)@", lambda name: c[name[1]][1:], text)
    (folder / template.name).write_text(text)

theme = pointer(c)
(folder / "cursor.json").write_text(json.dumps(theme))
if not (icons / theme["name"]).exists():
    subprocess.run([sys.executable, CAVE / "cursor.py", folder / "cursor", folder / "cursor.json"], check=True, stdout=subprocess.DEVNULL)
    icons.mkdir(parents=True, exist_ok=True)
    (folder / "cursor").rename(icons / theme["name"])
(folder / "cursor").symlink_to(icons / theme["name"])
if not os.path.lexists(icons / "cave"):  # for programs that only know a theme's name at their start
    (icons / "cave").symlink_to(state / "look/cursor")

link = state / f"link-{os.getpid()}"
link.symlink_to(folder.name)
link.rename(state / "look")
if len(sys.argv) > 1 and prefs.get("accent") != wanted:
    prefs_file.write_text(json.dumps(prefs | {"accent": wanted}, indent=4))  # the shell follows this file

# Running apps: niri reloads, kitty rereads its config, Firefox notices by itself. Others take it
# at their next start.
quiet("dconf", "write", "/org/gnome/desktop/interface/cursor-theme", f"'{theme['name']}'")
if os.environ.get("NIRI_SOCKET"):
    quiet("niri", "msg", "action", "load-config-file")
quiet("pkill", "-USR1", "-u", str(os.getuid()), "-x", r"\.kitty-wrapped|kitty")

for old in state.glob("look-*"):
    if old != folder:
        shutil.rmtree(old, ignore_errors=True)
for old in icons.glob("cave-*"):
    if old.name != theme["name"]:
        shutil.rmtree(old, ignore_errors=True)
