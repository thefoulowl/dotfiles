-- floating utilities, centred
hl.window_rule({
    name = "float-utils",
    match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol|nm-connection-editor|blueman-manager)$" },
    float = true, size = { 800, 600 }, center = true,
})
hl.window_rule({
    name = "float-portal",
    match = { class = "^(xdg-desktop-portal-gtk)$" },
    float = true, center = true,
})
hl.window_rule({
    name = "float-file-dialogs",
    match = { title = "^(Open File|Save File|Open Folder|Choose Files|File Upload)$" },
    float = true, size = { 1000, 700 }, center = true,
})
hl.window_rule({
    name = "float-viewers",
    match = { class = "^(imv|mpv)$" },
    float = true, center = true,
})

-- picture-in-picture: pinned, small, bottom right
hl.window_rule({
    name = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true, pin = true, size = { 480, 270 }, move = "monitor_w-500 monitor_h-320",
})

-- fullscreen video: fully opaque, never dimmed
hl.window_rule({
    name = "fullscreen-opaque",
    match = { fullscreen = true },
    opacity = "1.0 override", no_dim = true,
})

-- scratchpad terminal (spawned with --app-id scratch) lives on the special workspace
hl.window_rule({
    name = "scratch",
    match = { class = "^(scratch)$" },
    float = true, size = { "monitor_w*0.6", "monitor_h*0.6" }, center = true, workspace = "special:scratch",
})

-- blur behind the bar, launcher and notifications
hl.layer_rule({ match = { namespace = "^(waybar|rofi|notifications)$" }, blur = true, ignore_alpha = 0.3 })
