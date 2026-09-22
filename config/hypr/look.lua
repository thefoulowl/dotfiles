hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 1,
        col = {
            active_border   = C.rgba(C.amber),
            inactive_border = C.rgba(C.edge),
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 0.96,
        dim_inactive = true,
        dim_strength = 0.08,
        blur = {
            enabled = true,
            size = 4,
            passes = 2,
            vibrancy = 0.1,
            popups = true,
        },
        shadow = {
            enabled = true,
            range = 12,
            render_power = 3,
            color = 0x99000000,
        },
    },
    animations = { enabled = true },
    dwindle = {
        pseudotile = true,
        preserve_split = true,
        force_split = 2,
    },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = false,
            tap_to_click = true,
            clickfinger_behavior = true,
            disable_while_typing = true,
        },
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        focus_on_activate = true,
        vfr = true,
        background_color = 0xff0b0c0e,
    },
    cursor = { inactive_timeout = 5 },
})

-- fast, decisive curves; nothing bounces
hl.curve("snap", { type = "bezier", points = { {0.2, 0.9}, {0.1, 1.0} } })
hl.curve("out",  { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.0} } })
hl.animation({ leaf = "windows",    enabled = true, speed = 3, bezier = "snap", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "out",  style = "slide" })
hl.animation({ leaf = "border",     enabled = true, speed = 4, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "layers",     enabled = true, speed = 3, bezier = "snap", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "snap", style = "slidefade 15%" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
