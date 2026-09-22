#!/usr/bin/env bash
# Hyprland setup, Arch. Installs packages, symlinks ~/.config to this repo
# (so edits stay tracked), installs greetd as the login manager.
# Run as your normal user (NOT sudo ./install.sh — it sudo's the bits that need it).
# Safe to re-run; anything replaced is moved to *.bak-<timestamp>.
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then
    echo "run as your user, not root: ./install.sh  (it calls sudo where needed)" >&2
    exit 1
fi
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"
backup() { if [ -e "$1" ] && [ ! -L "$1" ]; then mv "$1" "$1.bak-$TS"; echo "    backed up $1"; fi; }

echo "==> packages"
sudo pacman -S --needed --noconfirm \
    hyprland hyprlock hypridle hyprpaper hyprsunset hyprpolkitagent \
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
    waybar rofi foot mako swayosd \
    grim slurp wl-clipboard cliphist jq \
    brightnessctl playerctl pavucontrol \
    networkmanager bluez bluez-utils \
    greetd greetd-tuigreet \
    qt5-wayland qt6-wayland qt6ct \
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji \
    python python-pillow yazi btop fastfetch power-profiles-daemon \
    imv mpv satty hyprpicker meson ninja

echo "==> ~/.config"
# drop symlinks into this repo that no longer resolve (leftovers of old setups)
for l in ~/.config/* ~/.config/systemd/user/* ~/.local/bin/* ~/.bashrc ~/.inputrc; do
    [ -L "$l" ] && [ ! -e "$l" ] && rm -f "$l" && echo "    removed dangling $l"
done
mkdir -p ~/.config ~/.local/bin ~/.local/state ~/Pictures/wallpapers ~/Pictures/shots
for c in "$REPO"/config/*; do
    n=$(basename "$c")
    backup ~/.config/"$n"
    ln -sfn "$c" ~/.config/"$n"
done
backup ~/.config/wallpaper
ln -sfn "$REPO/wallpaper" ~/.config/wallpaper
for b in "$REPO"/bin/*; do ln -sfn "$b" ~/.local/bin/"$(basename "$b")"; done
backup ~/.config/mimeapps.list; ln -sfn "$REPO/config/mimeapps/mimeapps.list" ~/.config/mimeapps.list
backup ~/.bashrc;  ln -sfn "$REPO/bashrc"  ~/.bashrc
backup ~/.inputrc; ln -sfn "$REPO/inputrc" ~/.inputrc

echo "==> wallpaper"
[ -f "$REPO/wallpaper/wall.png" ] || python3 "$REPO/wallpaper/generate.py"

echo "==> live wallpaper (mpvpaper, AUR — built here, no helper needed)"
if ! command -v mpvpaper >/dev/null; then
    tmp=$(mktemp -d)
    git clone -q https://aur.archlinux.org/mpvpaper.git "$tmp/mpvpaper" &&
    (cd "$tmp/mpvpaper" && makepkg -si --noconfirm) || echo "    skipped — build it later with bin/livepaper's note"
    rm -rf "$tmp"
fi
[ -f "$REPO/wallpaper/smoke.mp4" ] || python3 "$REPO/wallpaper/smoke.py"

echo "==> power profiles (auto switch on AC/battery)"
sudo install -Dm644 "$REPO/etc/udev/rules.d/90-power-profile.rules" /etc/udev/rules.d/90-power-profile.rules
sudo udevadm control --reload
sudo systemctl enable --now power-profiles-daemon.service 2>/dev/null || true

echo "==> login manager (greetd + tuigreet)"
sudo install -Dm644 "$REPO/etc/greetd/config.toml" /etc/greetd/config.toml
for dm in ly@tty1 ly sddm gdm lightdm; do
    systemctl is-enabled -q "$dm.service" 2>/dev/null && sudo systemctl disable "$dm.service" && echo "    disabled $dm"
done
sudo systemctl enable greetd.service
# wifi: NetworkManager drives iwd (keeps iwd's saved networks; no wpa_supplicant)
sudo install -Dm644 "$REPO/etc/NetworkManager/conf.d/wifi_backend.conf" /etc/NetworkManager/conf.d/wifi_backend.conf
sudo systemctl disable --now wpa_supplicant.service 2>/dev/null || true
sudo systemctl enable iwd.service NetworkManager.service bluetooth.service 2>/dev/null || true

echo
echo "done. reboot -> greetd -> Hyprland."
echo "  Super+Return terminal   Super+D launcher    Super+Escape power"
echo "  Super+X lock            Super+W wallpaper   Super+I wifi"
echo "  Super+P area shot       Super+V clipboard   Super+\` scratch terminal"
echo "  Super+/ shows every keybind. After launching Firefox once, run"
echo "  firefox-theme to apply the matching browser chrome."
