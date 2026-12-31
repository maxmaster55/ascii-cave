# ASCII Cave

**A desktop shell for [niri](https://github.com/YaLTeR/niri) drawn entirely in letters: a cave, lit by a campfire that never stops moving.**
Bar, launcher, control center, settings window, notifications and lock screen, all made of characters, all in one colour you can change with one command.

![niri](https://img.shields.io/badge/niri-wayland-f28f38?style=flat-square&labelColor=0b0b10)
![Quickshell](https://img.shields.io/badge/Quickshell-QML-f28f38?style=flat-square&labelColor=0b0b10)
![NixOS](https://img.shields.io/badge/NixOS-flake-7cc7ff?style=flat-square&labelColor=0b0b10)
![Licence](https://img.shields.io/badge/licence-GPL--3.0-7ddc6f?style=flat-square&labelColor=0b0b10)

![The desktop: a cave of ASCII characters with a burning campfire, a big clock, system meters, the weather and a calendar](docs/cave.gif)

[Look](#look) · [Install on NixOS](#install-on-nixos) · [Install elsewhere](#install-on-other-distributions) · [Keys](#keys-and-commands) · [Colours](#colours) · [Apps](#match-your-apps) · [Settings](#settings-for-your-machine) · [How it works](#how-it-works)

## Look

| | |
| --- | --- |
| ![The cave lights up from one spark](docs/login.gif) | ![A plug shoots into a 3D battery, lightning runs over the screen and fire fills the battery](docs/charger.gif) |
| **Login.** A spark falls and the fire lights the cave. | **Charger.** A 3D battery in letters takes the plug and fills with fire. |
| ![The launcher, with the icon of Blender drawn in characters](docs/launcher.png) | ![The control center over the desktop](docs/control.png) |
| **Launcher.** App icons are redrawn in letters. | **Control center.** Wi-Fi, Bluetooth, sound, power, music, messages. |
| ![The settings window, searching for look](docs/settings.png) | ![The lock screen with a large clock](docs/lock.png) |
| **Settings.** A window for everything, with a search. | **Lock screen.** The fire keeps burning. |

**Every icon in the bar has a small panel of its own.** Click it to join a Wi-Fi network, connect your headphones, pick the
speakers, or see how long the battery lasts. The wheel over brightness and volume changes them right away.

![Small panels under their icons in the bar: Wi-Fi networks, Bluetooth devices, messages and the battery](docs/panels.png)

It is light, too. On a 2020 laptop with Intel graphics the moving cave takes about 2% of one CPU core and 3% of the GPU.
On battery it rests behind windows, and it stops in the power saver profile.

## Install on NixOS

Add the flake:

```nix
# flake.nix
inputs.ascii-cave = {
  url = "github:maxmaster55/ascii-cave";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS: niri, the lock screen's password check, sound, network, battery, font
imports = [ inputs.ascii-cave.nixosModules.default ];
programs.ascii-cave.enable = true;
```

```nix
# Home Manager: the shell itself, its services and the colours of your apps
imports = [ inputs.ascii-cave.homeModules.default ];
programs.ascii-cave.enable = true;
```

Then add this line at the end of `~/.config/niri/config.kdl`, and log in again:

```kdl
include "cave.kdl"
```

## Install on other distributions

You need systemd, niri 25.11 or newer (for `include`), and these:

| For | Programs |
| --- | --- |
| Running | [Quickshell](https://quickshell.org) 0.3, `python3`, `swayidle`, `swaylock`, `curl`, `xcursorgen`, `brightnessctl`, WirePlumber (`wpctl`), `dconf`, `notify-send`, `ip` |
| The look | [JetBrainsMono Nerd Font](https://www.nerdfonts.com) |
| Building | `make`, `node`, `qsb` (Qt Shader Tools) |
| If you want them | `cava` (music in the bar), `wlsunset` (night light), NetworkManager, BlueZ, UPower, power-profiles-daemon |

```sh
git clone https://github.com/maxmaster55/ascii-cave
cd ascii-cave
make install        # into ~/.local, which has to be in your PATH
cave setup          # links the colour files; leaves your own files alone
```

Add `include "cave.kdl"` at the end of `~/.config/niri/config.kdl`, and log in again.

> [!IMPORTANT]
> The lock screen checks your password with the PAM service `swaylock`. The `swaylock` package normally brings
> `/etc/pam.d/swaylock`. **Make sure the file is there before you lock the screen**, or no password will work.

Only NixOS has been tested so far. If something is missing on your distribution, please open an issue.

If you already run a bar, a notification service or a wallpaper program, stop it first.
To remove the cave: `make uninstall`, and take the `include` line out again.

## Keys and commands

| Key | Command | |
| --- | --- | --- |
| `Mod+D` | `cave launcher` | Open the launcher |
| `Mod+S` | `cave control` | Open the control center |
| `Mod+Shift+S` | `cave settings` | Open the settings |
| `Super+Alt+L` | `cave lock` | Lock the screen |
| Volume and brightness keys | `cave volume-up`, `cave brightness-down`, … | Change it and show it |

They are in `~/.config/niri/cave.kdl`. With `make install` that copy is yours to edit. On NixOS, put your own binds after the `include` line.

## Colours

![The desktop in ember, green, ice and pink](docs/colours.png)

```sh
cave look ice          # ember, green, ice or pink
cave look '#b48cff'    # or any colour
```

Everything follows at once: the cave, window frames, the mouse pointer and your apps.

![The pointer burns and drops sparks, the waiting cursor is a campfire, the hand has a hot fingertip](docs/cursor.gif)

The pointer is typed out in letters as well, and it burns. In the power saver profile it holds still.
The settings window has the same choice under *look*.

## Match your apps

`cave setup`, or the Home Manager module, puts a colour file next to each app's own settings. Most need one line from you:

| App | Add this |
| --- | --- |
| kitty | `include look.conf` in `kitty.conf` |
| fuzzel | `include=~/.config/fuzzel/look.ini` in `fuzzel.ini` |
| btop | `color_theme = "cave"` in `btop.conf` |
| GTK 3 and 4 | `@import url("look.css");` at the top of `gtk.css` |
| Qt | choose the colour scheme `look` in `qt5ct` or `qt6ct` |

**Firefox on NixOS** changes colour while it runs:

```nix
programs.firefox.package = pkgs.firefox.override (inputs.ascii-cave.lib.firefoxLook pkgs);
```

**Firefox elsewhere** picks the colour up at its next start: set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true` in
`about:config`, and link `~/.config/firefox-look/look.css` to both `chrome/userChrome.css` and `chrome/userContent.css` in your profile folder.

## Settings for your machine

Parts your computer does not have, such as a battery or a backlight, are left out. The cave is drawn for 1920×1080 and
scaled to other screens. It lives on one screen.

These variables go into `systemctl --user edit cave-shell`, or into `programs.ascii-cave.environment` with Home Manager:

| Variable | What it does |
| --- | --- |
| `CAVE_SCREEN` | The screen to use, for example `DP-1`. `niri msg outputs` lists them. |
| `CAVE_CARD_SLOT` | The PCI slot above an NVIDIA card that may be switched off at login, for example `0000:00:01.0`. |
| `TERMINAL` | The terminal for programs that need one. |

## How it works

| Path | What it is |
| --- | --- |
| [`shell/`](shell) | The desktop, in QML for Quickshell. A saved change shows at once. |
| [`world/`](world) | The cave. A script draws the rock once, and shaders light it and pick a letter for every cell. The login and charger scenes are here too. |
| [`look.json`](look.json) | Font, palette and accents. |
| [`look.py`](look.py), [`apps/`](apps) | Write each app's colour file from the accent. |
| [`cursor.py`](cursor.py) | Types out the mouse pointer. |
| [`bin/cave`](bin/cave) | The one command, used by the keys and the services. |

To work on it, run `make` in a clone and then `bin/cave run`. With Home Manager, set `programs.ascii-cave.live` to the path of your clone.

If the shell ever crashes while the screen is locked, `swaylock` takes over, so the screen stays locked.

## Licence

[GPL-3.0](LICENSE). The pictures here were taken with made-up data.
