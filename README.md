# dotfiles

Hyprland on Arch. Industrial: graphite, bone text, one amber accent, hard
1px edges, tight gaps, mono everything. No rounded bubbles.

![bg](https://img.shields.io/badge/bg-%230b0c0e-0b0c0e) ![fg](https://img.shields.io/badge/fg-%23d6d3c9-d6d3c9) ![amber](https://img.shields.io/badge/accent-%23e0a030-e0a030)

## Stack

| Piece | Notes |
|---|---|
| **hyprland** | dwindle, no gaps, 1px amber border, 0 rounding, light blur, snappy 0.3s curves, 3-finger workspace swipe |
| **waybar** | plated 30px strip: Arch button → power menu, workspaces, window, clock+date, mpris, cpu/mem/temp cluster, power profile, DND, wifi, bluetooth, volume, backlight, battery, tray — every plate clickable and scrollable |
| **rofi** | launcher, run, window switcher, clipboard, wifi, bluetooth, power, wallpaper, notification history — one flat dark theme (rofi's built-in theme is unloaded), amber left-rule on selection |
| **foot** | terminal at 78% alpha, so the live smoke drifts behind your text; beam cursor, amber selection |
| **mako** | notifications, top-right, 1px edge, amber progress |
| **swayosd** | volume / brightness / caps-lock overlay |
| **hyprlock** | blurred screenshot, big clock + date + battery top-left, amber input bottom-left |
| **hypridle** | dim at 5 min, lock at 10, screen off at 15, lock before sleep |
| **hyprpaper** | generated wallpaper (`wallpaper/generate.py`): engineering grid, horizon, amber corner brackets — no binary assets |
| **live smoke** | `config/hypr/shaders/smoke.glsl` — the wallpaper as a GLSL shader: grid, horizon and brackets drawn per frame, with smoke advected through a curling flow field so it drifts in any direction and never repeats. `livepaper` runs it through mpvpaper (3% CPU; the work is on the GPU), paused whenever a window covers the desktop and off on battery. `Super+Alt+W` toggles |
| **hyprsunset** | night light toggle, remembered across logins |
| **power-profiles** | `bin/powerprofile` over D-Bus; udev flips to power-saver on unplug, balanced on AC; bar icon + `Super+F1` cycles |
| **mako DND** | `bin/dnd` toggles do-not-disturb (bell appears in the bar) and lists notification history in rofi |
| **greetd + tuigreet** | TUI login, remembers your user, launches Hyprland |
| **GTK 3/4** | Adwaita-dark recoloured graphite/amber, no CSD buttons |
| **Qt** | qt6ct with a matching custom palette, so Qt dialogs (polkit) aren't stock-light |
| **Firefox** | `userChrome.css` + `userContent.css` + prefs: graphite chrome, no titlebar, and a new tab stripped of every stock widget — logo, search box, top sites, weather, stories — replaced by the rice's own mark. `firefox-theme list` shows profiles, `firefox-theme install <name>` targets one (Firefox 155+ keeps profiles under `~/.config/mozilla`) |
| **fetch** | `fetch` animates the panel in line by line on every new terminal; `fetch --live` redraws it once a second on the alternate screen; `fetch --plain` for pipes. A large two-tone Arch logo inside the wallpaper's corner brackets, beside a rail of `system` / `desktop` / `hardware` / `network` rows with monochrome amber usage bars — scaled for a fullscreen terminal (110 of 115 columns) |
| **satty** | screenshots open in an annotator before they land in `~/Pictures/shots` |
| **udiskie** | mounts removable drives at login and on insertion, with desktop notifications |
| **idle-guard** | holds a logind idle inhibitor while a player is playing (or mpv or VLC is fullscreen), so films don't get dimmed or locked mid-scene |
| **pipewire / wireplumber** | Bluetooth speaker EQ profiles + `goforit` (hardware-specific, predates this rice) |
| **neovim** | `lua/plugins/*.lua`, one file per plugin — matches typecraft's "Neovim for Newbs"; `lazy-lock.json` pins versions |

## Keys (`Super` = mod)

| Key | Action |
|---|---|
| `Super+Return` | terminal |
| `Super+D` / `Super+Shift+Return` | app launcher / run command |
| `Super+E` | file manager (yazi) |
| `` Super+` `` / `` Super+Shift+` `` | toggle scratchpad terminal / spawn one |
| `Super+Q` | close |
| `Super+F` / `Super+M` | fullscreen / maximize |
| `Super+Space` / `Super+Shift+Space` | float / pin |
| `Super+H J K L` (+`Shift` / +`Ctrl`) | focus / move / resize (focus up is `Super+Up`; `Super+K` is taken, below) |
| `Alt+Tab` | cycle windows |
| `Super+1..0` (+`Shift`) | workspace / move window there |
| `Super+Tab` / `Super+[ ]` | previous workspace / prev-next |
| `Super+S` / `Super+T` / `Super+C` | toggle split / pseudotile / centre |
| `Print` / `Super+P` / `Super+Shift+P` | screenshot full / area / window → `~/Pictures/shots` + clipboard |
| `Super+V` | clipboard history |
| `Super+I` / `Super+Shift+I` | wifi picker / bluetooth menu |
| `Super+W` | wallpaper picker (`~/Pictures/wallpapers`) |
| `Super+N` | night light |
| `Super+Alt+W` | live wallpaper on/off |
| `Super+Shift+N` | do-not-disturb toggle |
| `Super+Shift+V` | notification history |
| `Super+F1` | cycle power profile |
| `Super+X` | lock |
| `Super+K` | disable keyboard + touchpad; `Super+K` again re-enables (works under the lock screen, unlocks on config reload) |
| `Super+Escape` | power menu |
| `Super+Shift+B` | toggle bar |
| `Super+/` | **cheatsheet: every keybind**, read live from Hyprland |
| `Super+Shift+R` | reload config |

## Ubuntu 26.04 port

The Lua configs (`config/hypr/*.lua`) need **Hyprland >= 0.56**. Ubuntu 26.04 ships
**0.53.3**, which reads hyprlang only — so `config/hypr/*.conf` are hyprlang
translations of the same configuration. Hyprland prefers `hyprland.conf`, so both
sets can coexist: Arch/newer uses the Lua, Ubuntu uses the `.conf`.

Validated: Hyprland 0.53.3 parses the `.conf` set with zero config errors, zero
unknown options and zero deprecation warnings.

### Differences on Ubuntu

| Arch | Ubuntu | Why |
|---|---|---|
| Lua config | hyprlang `.conf` | 0.53.3 predates Lua support |
| `Super+K` swallows all input | touchpad only (`bin/inputlock`) | hyprlang has no catch-all bind |
| `hyprsunset` | `wlsunset` via shim in `~/.local/bin` | not packaged |
| `satty` | `swappy` via shim in `~/.local/bin` | not packaged |
| `yazi` file manager | `nemo` | dropped by choice |
| `greetd` + `tuigreet` | GDM retained | keeps a working login while testing |
| NetworkManager -> `iwd` | left on wpa_supplicant | switching backends mid-session risks connectivity |
| `mpvpaper` from AUR | built from source to `/usr/local/bin` | not packaged |

Shims live in `~/.local/bin` so the scripts in `bin/` run unmodified.

### Fixed during the port

`config/hypr/hyprpaper.conf` and `etc/udev/rules.d/90-power-profile.rules` both
hardcoded `/home/thefoulowl` and `su thefoulowl`; these are now `$HOME` / the live
user and would otherwise have failed silently.

## Install

```sh
git clone https://github.com/thefoulowl/dotfiles ~/dotfiles
~/dotfiles/install.sh    # as your user; it sudo's for packages + greetd
```

`~/.config/*` are symlinks into the repo, so editing live configs edits the
repo. Reboot when it finishes; greetd replaces whatever login manager was
enabled.

### Installing on Debian / Ubuntu

```sh
git clone https://github.com/thefoulowl/dotfiles ~/dotfiles
~/dotfiles/install_deb.sh                  # rice only, keeps your login manager
~/dotfiles/install_deb.sh --login-manager  # + greetd/tuigreet
# reboot, verify Hyprland starts, THEN:
~/dotfiles/install_deb.sh --strip-gnome
```

`install_deb.sh` is the Debian-family counterpart to `install.sh`. It handles every
package-name difference, builds `mpvpaper` from source, fetches the Nerd Font
(not packaged), installs shims so `bin/` runs unmodified, rewrites paths hardcoded
to another user, and sets the dconf keys and portal backends that GNOME used to
provide. `--strip-gnome` **refuses to run** unless greetd is already active, because
purging `gnome-shell` removes `gdm3` as a hard dependency and would leave no login
manager.

## Palette

`config/hypr/colors.conf` is the reference; the same hex values are
repeated in waybar, rofi, foot, mako, swayosd and GTK — `grep -r e0a030`
finds every accent use if you want to retheme.

### Repo location

The repo does not have to live in `$HOME`. If it is elsewhere (this machine keeps it
in `/opt/dotfiles`), `install_deb.sh` creates `~/.pleasekeepme -> <repo>` and links
every config **through that symlink**, so relocating later means changing one link
rather than twenty. `/opt` is root-owned by default, so the installer expects the
repo to be chowned to you — otherwise "editing the live config edits the repo" would
require sudo.
