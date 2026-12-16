hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    -- automount USB drives, with a notification
    hl.exec_cmd("udiskie --notify --no-tray")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/nightlight restore")
    -- keep hypridle out of the way while something is playing
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/idle-guard")
    -- live smoke over the wallpaper, but only on AC
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/livepaper auto")
end)
