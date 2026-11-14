local mod  = "SUPER"
local term = "foot"
local bin  = os.getenv("HOME") .. "/.local/bin/"
local function run(cmd) return hl.dsp.exec_cmd(cmd) end
local function menu(cmd) return run("pkill rofi || " .. cmd) end

-- apps --------------------------------------------------------------------
hl.bind(mod .. " + Return",         run(term), { description = "terminal" })
hl.bind(mod .. " + D",              menu("rofi -show drun"), { description = "app launcher" })
hl.bind(mod .. " + SHIFT + Return", menu("rofi -show run"), { description = "run a command" })
hl.bind(mod .. " + E",              run(term .. " -e yazi"), { description = "file manager" })
hl.bind(mod .. " + B",              run("xdg-open https://"), { description = "browser" })
hl.bind(mod .. " + V",              menu("cliphist list | rofi -dmenu -p clip | cliphist decode | wl-copy"), { description = "clipboard history" })
hl.bind(mod .. " + Escape",         menu(bin .. "powermenu"), { description = "power menu" })
hl.bind(mod .. " + W",              menu(bin .. "wallpaper"), { description = "wallpaper picker" })
hl.bind(mod .. " + I",              menu(bin .. "wifi"), { description = "wifi" })
hl.bind(mod .. " + SHIFT + I",      menu(bin .. "bluetooth"), { description = "bluetooth" })
hl.bind(mod .. " + X",              run("hyprlock"), { description = "lock screen" })
hl.bind(mod .. " + N",              run(bin .. "nightlight"), { description = "night light" })
hl.bind(mod .. " + ALT + W",        run(bin .. "livepaper toggle"), { description = "live wallpaper" })
hl.bind(mod .. " + SHIFT + N",      run(bin .. "dnd"), { description = "do not disturb" })
hl.bind(mod .. " + SHIFT + V",      menu(bin .. "dnd history"), { description = "notification history" })
hl.bind(mod .. " + F1",             run(bin .. "powerprofile next"), { description = "cycle power profile" })
hl.bind(mod .. " + slash",          menu(bin .. "keys"), { description = "this cheatsheet" })
hl.bind(mod .. " + SHIFT + B",      run("pkill -SIGUSR1 waybar"), { description = "toggle bar" })

-- scratchpad terminal: drop-down on the special workspace
hl.bind(mod .. " + grave",         hl.dsp.workspace.toggle_special("scratch"), { description = "scratchpad terminal" })
hl.bind(mod .. " + SHIFT + grave", run(term .. " --app-id scratch"), { description = "new scratchpad terminal" })

-- screenshots ------------------------------------------------------------
hl.bind("Print",              run(bin .. "screenshot full"), { description = "screenshot: full" })
hl.bind(mod .. " + P",         run(bin .. "screenshot area"), { description = "screenshot: area" })
hl.bind(mod .. " + SHIFT + P", run(bin .. "screenshot window"), { description = "screenshot: window" })

-- windows ----------------------------------------------------------------
hl.bind(mod .. " + Q",             hl.dsp.window.close(), { description = "close window" })
hl.bind(mod .. " + F",             hl.dsp.window.fullscreen({ mode = "fullscreen" }), { description = "fullscreen" })
hl.bind(mod .. " + M",             hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "maximize" })
hl.bind(mod .. " + Space",         hl.dsp.window.float(), { description = "toggle floating" })
hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.pin(), { description = "pin window" })
hl.bind(mod .. " + T",             hl.dsp.window.pseudo(), { description = "pseudotile" })
hl.bind(mod .. " + S",             hl.dsp.layout("togglesplit"), { description = "toggle split" })
hl.bind(mod .. " + C",             hl.dsp.window.center(), { description = "centre window" })

local dirs = { H = "left", L = "right", K = "up", J = "down",
               left = "left", right = "right", up = "up", down = "down" }
for key, dir in pairs(dirs) do
    if key ~= "K" then -- SUPER+K is the keyboard/touchpad lock (inputlock.lua); SUPER+Up still focuses up
        hl.bind(mod .. " + " .. key,         hl.dsp.focus({ direction = dir }), { description = "focus " .. dir })
    end
    hl.bind(mod .. " + SHIFT + " .. key,     hl.dsp.window.move({ direction = dir }), { description = "move window " .. dir })
end
hl.bind(mod .. " + CTRL + H", hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true, description = "resize window" })
hl.bind(mod .. " + CTRL + L", hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true, description = "resize window" })
hl.bind(mod .. " + CTRL + K", hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true, description = "resize window" })
hl.bind(mod .. " + CTRL + J", hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true, description = "resize window" })

hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
end, { description = "cycle windows" })
hl.bind("ALT + SHIFT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
    hl.dispatch(hl.dsp.window.bring_to_top())
end, { description = "cycle windows back" })

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- workspaces -------------------------------------------------------------
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,           hl.dsp.focus({ workspace = i }), { description = "workspace " .. i })
    hl.bind(mod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }), { description = "move to workspace " .. i })
end
hl.bind(mod .. " + Tab",          hl.dsp.focus({ workspace = "previous" }), { description = "previous workspace" })
hl.bind(mod .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }), { description = "next workspace" })
hl.bind(mod .. " + bracketleft",  hl.dsp.focus({ workspace = "e-1" }), { description = "previous workspace" })
hl.bind(mod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }), { description = "next workspace" })
hl.bind(mod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }), { description = "previous workspace" })

-- hardware keys ----------------------------------------------------------
local held = { locked = true, repeating = true }
local lock = { locked = true }
hl.bind("XF86AudioRaiseVolume",  run("swayosd-client --output-volume +5 --max-volume 100"), held)
hl.bind("XF86AudioLowerVolume",  run("swayosd-client --output-volume -5"), held)
hl.bind("XF86AudioMute",         run("swayosd-client --output-volume mute-toggle"), lock)
hl.bind("XF86AudioMicMute",      run("swayosd-client --input-volume mute-toggle"), lock)
hl.bind("XF86MonBrightnessUp",   run("swayosd-client --brightness +5"), held)
hl.bind("XF86MonBrightnessDown", run("swayosd-client --brightness -5"), held)
hl.bind("XF86AudioPlay",         run("playerctl play-pause"), lock)
hl.bind("XF86AudioNext",         run("playerctl next"), lock)
hl.bind("XF86AudioPrev",         run("playerctl previous"), lock)
hl.bind("Caps_Lock",             run("swayosd-client --caps-lock"), { locked = true, non_consuming = true })

-- session ----------------------------------------------------------------
hl.bind(mod .. " + SHIFT + R",        function() hl.dispatch(hl.dsp.reload_config()); hl.dispatch(run("notify-send -a hypr reloaded")) end, { description = "reload config" })
hl.bind(mod .. " + SHIFT + CTRL + Q", hl.dsp.exit(), { description = "quit Hyprland" })
