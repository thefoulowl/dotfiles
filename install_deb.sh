#!/usr/bin/env bash
# ============================================================================
# install_deb.sh - the Arch rice, on Debian/Ubuntu.
#
# Companion to install.sh (Arch/pacman). Everything that differs between the
# two distros is handled here, with the reason stated inline.
#
#   ./install_deb.sh                 install the rice (safe, idempotent)
#   ./install_deb.sh --login-manager install+enable greetd (replaces gdm/lightdm)
#   ./install_deb.sh --strip-gnome   remove GNOME *after* greetd is verified
#   ./install_deb.sh --all           rice + login manager (NOT --strip-gnome)
#
# Run as your normal user. It sudo's the parts that need it.
# Anything replaced is moved to *.bak-<timestamp>.
# ============================================================================
set -euo pipefail

[ "$(id -u)" -ne 0 ] || { echo "run as your user, not root (it calls sudo itself)" >&2; exit 1; }
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# If the repo lives outside $HOME (e.g. /opt/dotfiles), configs are linked THROUGH
# ~/.pleasekeepme so that relocating it later means changing one symlink, not twenty.
LINKROOT="$REPO"
case "$REPO" in
  "$HOME"/*) : ;;
  *) ln -sfn "$REPO" "$HOME/.pleasekeepme"; LINKROOT="$HOME/.pleasekeepme" ;;
esac
TS="$(date +%Y%m%d-%H%M%S)"
DO_LM=0; DO_STRIP=0
for a in "$@"; do case "$a" in
  --login-manager) DO_LM=1;;
  --strip-gnome)   DO_STRIP=1;;
  --all)           DO_LM=1;;
  -h|--help) sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 0;;
  *) echo "unknown option: $a" >&2; exit 1;;
esac; done

say(){ printf "\n\033[1;36m==> %s\033[0m\n" "$*"; }
note(){ printf "    %s\n" "$*"; }
warn(){ printf "    \033[33m! %s\033[0m\n" "$*"; }
backup(){ [ -e "$1" ] && [ ! -L "$1" ] && { mv "$1" "$1.bak-$TS"; note "backed up $1"; }; return 0; }
have(){ command -v "$1" >/dev/null 2>&1; }

# ---------------------------------------------------------------------------
say "sanity"
. /etc/os-release 2>/dev/null || true
note "${PRETTY_NAME:-unknown}  kernel $(uname -r)"
have apt-get || { echo "not a Debian-family system" >&2; exit 1; }

# ---------------------------------------------------------------------------
say "packages"
# Debian/Ubuntu name differences from the Arch list:
#   mako            -> mako-notifier
#   bluez-utils     -> bluez (bluetoothctl lives here)
#   ttf-jetbrains-mono-nerd -> NOT PACKAGED, fetched below
#   python-pillow   -> python3-pil
#   greetd-tuigreet -> tuigreet
#   qt5-wayland/qt6-wayland -> qt6-wayland (+ qt6ct)
# Not packaged at all, handled further down: hyprsunset, satty, mpvpaper, yazi
sudo apt-get update -q
sudo apt-get install -y \
  hyprland hyprlock hypridle hyprpaper hyprpolkitagent hyprpicker hyprland-qtutils \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  waybar rofi foot mako-notifier swayosd \
  grim slurp wl-clipboard cliphist jq \
  brightnessctl playerctl pavucontrol udiskie \
  network-manager bluez blueman \
  qt6-wayland qt6ct qml6-module-org-hyprland-style \
  fonts-noto fonts-noto-color-emoji \
  python3 python3-pil btop fastfetch power-profiles-daemon \
  imv mpv nemo nemo-fileroller file-roller neovim \
  wlsunset swappy \
  adwaita-icon-theme gnome-themes-extra
#   ^ adwaita-icon-theme + gnome-themes-extra are REQUIRED: config/gtk-3.0/settings.ini
#     asks for Adwaita-dark and the Adwaita cursor. Without them every GTK app and
#     your cursor fall back to a light default.

# ---------------------------------------------------------------------------
say "JetBrainsMono Nerd Font (not in Debian repos)"
if fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd"; then
  note "already installed"
else
  mkdir -p ~/.local/share/fonts
  tmp=$(mktemp -d)
  if curl -fsSL -o "$tmp/jbm.zip" \
      https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip; then
    (cd "$tmp" && unzip -oq jbm.zip && cp ./*.ttf ~/.local/share/fonts/ 2>/dev/null)
    fc-cache -f >/dev/null 2>&1
    note "installed $(fc-list | grep -ci 'JetBrainsMono Nerd') faces"
  else
    warn "font download failed - waybar/foot/rofi will show boxes instead of icons"
  fi
  rm -rf "$tmp"
fi

# ---------------------------------------------------------------------------
say "shims for tools Debian does not package"
mkdir -p ~/.local/bin
# These let bin/nightlight and bin/screenshot run UNMODIFIED.
cat > ~/.local/bin/hyprsunset <<'EOF'
#!/usr/bin/env bash
# shim: no hyprsunset in Debian. Map the subset bin/nightlight uses onto wlsunset.
temp=3800
while [ $# -gt 0 ]; do case "$1" in -t|--temperature) temp="$2"; shift 2;; *) shift;; esac; done
exec wlsunset -T $((temp + 1)) -t "$temp"
EOF
cat > ~/.local/bin/satty <<'EOF'
#!/usr/bin/env bash
# shim: no satty in Debian. Map satty's flags onto swappy.
infile=""; outfile=""
while [ $# -gt 0 ]; do case "$1" in
  --filename) infile="$2"; shift 2;;
  --output-filename) outfile="$2"; shift 2;;
  --copy-command) shift 2;;
  *) shift;; esac; done
[ -n "$infile" ] || { echo "satty-shim: no --filename" >&2; exit 1; }
if [ -n "$outfile" ]; then swappy -f "$infile" -o "$outfile"; else swappy -f "$infile"; fi
EOF
chmod +x ~/.local/bin/hyprsunset ~/.local/bin/satty
note "hyprsunset -> wlsunset, satty -> swappy"
# Debian ships imv as imv-wayland / imv-x11, with no plain `imv`
if ! have imv && have imv-wayland; then
  ln -sfn "$(command -v imv-wayland)" ~/.local/bin/imv; note "imv -> imv-wayland"
fi

# ---------------------------------------------------------------------------
say "mpvpaper (live wallpaper; not packaged, built from source)"
if have mpvpaper; then
  note "already installed: $(command -v mpvpaper)"
else
  sudo apt-get install -y libmpv-dev wayland-protocols libwayland-dev meson ninja-build cmake git >/dev/null
  tmp=$(mktemp -d)
  if git clone -q --depth 1 https://github.com/GhostNaN/mpvpaper "$tmp/mpvpaper" \
     && (cd "$tmp/mpvpaper" && meson setup build --prefix=/usr/local >/dev/null \
         && ninja -C build >/dev/null) \
     && sudo ninja -C "$tmp/mpvpaper/build" install >/dev/null; then
    note "installed $(command -v mpvpaper)"
  else
    warn "mpvpaper build failed - bin/livepaper will no-op (Super+Alt+W does nothing)"
  fi
  rm -rf "$tmp"
fi

# ---------------------------------------------------------------------------
say "~/.config"
mkdir -p ~/.config ~/.local/bin ~/.local/state ~/Pictures/wallpapers ~/Pictures/shots
# clear dangling symlinks left by previous setups
for l in ~/.config/* ~/.local/bin/* ~/.bashrc ~/.inputrc; do
  [ -L "$l" ] && [ ! -e "$l" ] && rm -f "$l" && note "removed dangling $l"
done
for c in "$REPO"/config/*; do
  n=$(basename "$c")
  [ "$n" = mimeapps ] && continue        # handled below
  backup ~/.config/"$n"
  ln -sfn "$LINKROOT/config/$n" ~/.config/"$n"
done
backup ~/.config/wallpaper;     ln -sfn "$LINKROOT/wallpaper" ~/.config/wallpaper
backup ~/.bashrc;               ln -sfn "$LINKROOT/bashrc"  ~/.bashrc
backup ~/.inputrc;              ln -sfn "$LINKROOT/inputrc" ~/.inputrc
for b in "$REPO"/bin/*; do ln -sfn "$LINKROOT/bin/$(basename "$b")" ~/.local/bin/"$(basename "$b")"; done
note "configs symlinked into the repo (editing live config edits the repo)"

# mimeapps: this rice drops yazi on Debian in favour of nemo
backup ~/.config/mimeapps.list
sed 's/yazi\.desktop/nemo.desktop/g' "$REPO/config/mimeapps/mimeapps.list" > ~/.config/mimeapps.list
note "mimeapps: yazi -> nemo"

# ---------------------------------------------------------------------------
say "hyprland config: hyprlang, not Lua"
# config/hypr/*.lua needs Hyprland >= 0.56. Debian/Ubuntu ship 0.53.x, which reads
# hyprlang only. Both sets live in the repo; Hyprland prefers hyprland.conf, so the
# .lua files are simply ignored here and still work on Arch.
HV=$(hyprctl version 2>/dev/null | grep -oE 'v?[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true)
note "Hyprland ${HV:-$(dpkg-query -Wf '${Version}' hyprland 2>/dev/null)} -> using config/hypr/*.conf"
[ -f "$REPO/config/hypr/hyprland.conf" ] || warn "config/hypr/hyprland.conf missing!"

# ---------------------------------------------------------------------------
say "paths hardcoded to another user"
# hyprpaper.conf and the udev rule both contained /home/<original-user> and
# 'su <original-user>'. These fail SILENTLY on any other machine.
for f in "$REPO"/config/hypr/hyprpaper.conf "$REPO"/etc/udev/rules.d/*.rules; do
  [ -f "$f" ] || continue
  if grep -qE "/home/[a-z_][a-z0-9_-]*" "$f" && ! grep -q "/home/$USER" "$f"; then
    sed -i -E "s|/home/[a-z_][a-z0-9_-]*/dotfiles|$REPO|g; s|/home/[a-z_][a-z0-9_-]*|$HOME|g" "$f"
    note "rewrote paths in $(basename "$f")"
  fi
  if grep -qE "su [a-z_][a-z0-9_-]* -c" "$f" && ! grep -q "su $USER -c" "$f"; then
    sed -i -E "s|su [a-z_][a-z0-9_-]* -c|su $USER -c|g" "$f"; note "rewrote user in $(basename "$f")"
  fi
done

# ---------------------------------------------------------------------------
say "wallpaper"
[ -f "$REPO/wallpaper/wall.png" ] || python3 "$REPO/wallpaper/generate.py"
note "$(ls -la "$REPO/wallpaper/wall.png" | awk '{print $5" bytes"}')"

# ---------------------------------------------------------------------------
say "dconf + portals (REQUIRED once GNOME is not installed)"
# GTK3/4 read dconf in preference to ~/.config/gtk-*/settings.ini. A stale value
# (e.g. a purged Yaru theme) silently drops every GTK app to a light theme.
# And without gnome-settings-daemon nothing answers org.freedesktop.appearance,
# so Firefox and GTK4 apps never learn that you prefer dark.
have gsettings && bash "$REPO/bin/apply-gsettings" 2>/dev/null || warn "gsettings unavailable"
mkdir -p ~/.config/xdg-desktop-portal
if [ -f "$REPO/config/xdg-desktop-portal/portals.conf" ]; then
  backup ~/.config/xdg-desktop-portal/portals.conf
  ln -sfn "$REPO/config/xdg-desktop-portal/portals.conf" ~/.config/xdg-desktop-portal/portals.conf
  note "portals.conf linked (Settings+FileChooser=gtk, Screenshot+ScreenCast=hyprland)"
fi

# ---------------------------------------------------------------------------
say "power profile switching on AC/battery"
if [ -f "$REPO/etc/udev/rules.d/90-power-profile.rules" ]; then
  sudo install -Dm644 "$REPO/etc/udev/rules.d/90-power-profile.rules" \
      /etc/udev/rules.d/90-power-profile.rules
  sudo udevadm control --reload
  sudo systemctl enable --now power-profiles-daemon.service >/dev/null 2>&1 || true
  note "udev rule installed"
fi

# ---------------------------------------------------------------------------
say "hardware video decode (Intel) - big battery win, easy to forget"
if lspci 2>/dev/null | grep -qi "intel.*graphics"; then
  sudo apt-get install -y intel-media-va-driver-non-free vainfo >/dev/null 2>&1 || true
  if vainfo >/dev/null 2>&1; then
    note "VA-API: $(vainfo 2>/dev/null | grep -c VAProfile) hardware codec profiles"
  else
    warn "VA-API not reporting - check 'vainfo' inside a Wayland session"
  fi
fi

# ---------------------------------------------------------------------------
if [ "$DO_LM" = 1 ]; then
say "login manager: greetd + tuigreet"
  sudo apt-get install -y greetd tuigreet
  # Debian's package creates '_greetd', NOT 'greeter' (Arch's name).
  GU=_greetd; getent passwd _greetd >/dev/null || GU=greeter
  sudo install -Dm644 "$REPO/etc/greetd/config.toml" /etc/greetd/config.toml
  sudo sed -i "s/^user = \".*\"/user = \"$GU\"/" /etc/greetd/config.toml
  # vt=1 is owned by getty@tty1 AND by any logged-in user -> greetd exits ENOENT.
  # Debian's own default is vt=7.
  sudo sed -i 's/^vt = 1$/vt = 7/' /etc/greetd/config.toml
  sudo usermod -aG video,input "$GU" 2>/dev/null || true
  sudo mkdir -p /var/cache/tuigreet && sudo chown "$GU:$GU" /var/cache/tuigreet
  note "user=$GU, vt=7"

  for dm in gdm3 gdm sddm lightdm ly; do
    systemctl is-enabled -q "$dm.service" 2>/dev/null && { sudo systemctl disable "$dm.service"; note "disabled $dm"; }
  done
  sudo systemctl enable greetd.service
  sudo systemctl reset-failed greetd.service 2>/dev/null || true
  if sudo systemctl restart greetd.service && sleep 3 && systemctl is-active -q greetd.service; then
    note "greetd ACTIVE on vt 7 - switch with Ctrl+Alt+F7"
  else
    warn "greetd failed to start. Diagnose with: sudo journalctl -u greetd -b"
    warn "You still have TTYs (Ctrl+Alt+F2) and can run 'start-hyprland' by hand."
  fi
fi

# ---------------------------------------------------------------------------
if [ "$DO_STRIP" = 1 ]; then
say "strip GNOME"
  # HARD REFUSAL. Purging gnome-shell removes gdm3 as a dependency, which kills the
  # running session. Learned the hard way.
  if ! systemctl is-active -q greetd.service; then
    echo "    REFUSING: greetd is not active." >&2
    echo "    Purging gnome-shell removes gdm3 (hard dependency) and you would have" >&2
    echo "    NO login manager. Run with --login-manager first, reboot, verify, then" >&2
    echo "    come back with --strip-gnome." >&2
    exit 1
  fi
  warn "this removes the GNOME session. greetd is active, so you keep a login."
  KEEP="adwaita-icon-theme gnome-themes-extra gnome-themes-extra-data gnome-keyring
        xdg-desktop-portal-gtk gnome-desktop3-data gnome-bluetooth-3-common"
  note "keeping (theme/secrets/portals depend on these):"; echo "$KEEP" | tr -s ' \n' ' ' | fold -w 76 -s | sed 's/^/      /'
  WANT="gnome-shell gnome-shell-common gnome-shell-ubuntu-extensions gnome-control-center
        gnome-control-center-data gnome-control-center-faces gnome-settings-daemon nautilus
        gnome-calendar gnome-characters gnome-clocks gnome-calculator gnome-text-editor
        gnome-disk-utility gnome-logs gnome-snapshot gnome-initial-setup gnome-remote-desktop
        gnome-user-docs yelp yelp-xsl seahorse baobab gnome-accessibility-themes
        yaru-theme-gtk yaru-theme-icon gnome-font-viewer gnome-tour gnome-system-monitor
        gnome-contacts gnome-maps gnome-weather gnome-connections totem evince cheese"
  # pass ONLY installed packages: apt aborts the whole transaction on an unknown name
  LIST=""; for p in $WANT; do dpkg -l "$p" 2>/dev/null | grep -q "^ii" && LIST="$LIST $p"; done
  [ -n "$LIST" ] && sudo apt-get purge -y $LIST || note "nothing to remove"
  # file-roller is pulled out by the purge; nemo wants it for archives
  sudo apt-get install -y file-roller nemo-fileroller >/dev/null 2>&1 || true
  # dconf may still name a theme we just deleted
  bash "$REPO/bin/apply-gsettings" >/dev/null 2>&1 || true
  note "GNOME removed; Adwaita-dark re-asserted in dconf"
fi

# ---------------------------------------------------------------------------
say "done"
cat <<'EOF'
    Log out, pick "Hyprland" at the login screen (with GDM: the GEAR icon on the
    PASSWORD screen, bottom-right - not on the user list). With greetd it is the
    default session.

      Super+Return terminal     Super+D launcher      Super+Escape power menu
      Super+X lock              Super+W wallpaper     Super+I wifi
      Super+P area shot         Super+V clipboard     Super+` scratch terminal
      Super+M maximise          Super+F fullscreen    Super+S flip split
      Super+/  shows every keybind

    After launching Firefox once:   firefox-theme
    Check the config parsed:        hyprctl configerrors
      40 "windowrulev2 is deprecated" lines are EXPECTED on Hyprland 0.53.x and
      harmless. Anything saying "invalid field" is real.
EOF

# ---------------------------------------------------------------------------
# NOTE FOR ANYONE (HUMAN OR AGENT) TOUCHING greetd ON A LIVE MACHINE
#
#   systemctl stop greetd        -> KILLS THE ACTIVE DESKTOP SESSION.
#   systemctl restart greetd     -> same.
#
# greetd is the PARENT of the session it launched. Stopping it terminates your
# compositor, your terminals and anything unsaved. Safe ways to work on it:
#
#   greetd -V / cat /etc/greetd/config.toml    inspect without touching the service
#   systemctl is-active greetd                check state
#   systemd-analyze verify greetd.service     validate the unit
#
# To test a change, reboot deliberately - do not bounce the service under a user.
# ---------------------------------------------------------------------------
