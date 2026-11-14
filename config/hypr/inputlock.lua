-- ~/.config/hypr/inputlock.lua
-- SUPER+K: disable keyboard + touchpad. SUPER+K again: re-enable.
--
-- Why it can't strand you:
--   * The keyboard is NEVER disabled at the device level (if it were, Hyprland
--     couldn't see SUPER+K either). Instead we enter the "inputlock" submap whose
--     catchall bind swallows every key except SUPER+K.
--   * The touchpad IS disabled for real (libinput closes the device).
--   * The unlock bind is `locked`, so it also works while hyprlock is up, and
--     binds are skipped under the lock screen, so you can still type your password.
--   * Fails open: a config reload, Hyprland restart, or any other way of leaving
--     the submap brings the touchpad back.

local SUBMAP   = "inputlock"
local POINTERS = { "ftcs0038:00-2808:0106-touchpad", "ftcs0038:00-2808:0106-mouse" }

local note

local function set_pointers(on)
    for _, name in ipairs(POINTERS) do
        pcall(hl.device, { name = name, enabled = on })
    end
end

-- cosmetic; never allowed to break lock/unlock
local function notify(text, color, timeout)
    pcall(function()
        if note then note:dismiss() end
        note = hl.notification.create({ text = text, color = color, timeout = timeout })
    end)
end

local function lock()
    hl.dispatch(hl.dsp.submap(SUBMAP))
    set_pointers(false)
    notify("Keyboard + touchpad disabled  -  SUPER+K to re-enable", "rgb(ffb000)", 86400000)
end

local function unlock()
    hl.dispatch(hl.dsp.submap("reset"))
    set_pointers(true)
    notify("Keyboard + touchpad enabled", "rgb(7fbf7f)", 2000)
end

hl.define_submap(SUBMAP, function()
    hl.bind("SUPER + K", unlock, { locked = true, description = "re-enable keyboard + touchpad" })
    hl.bind("catchall", hl.dsp.no_op())
end)

hl.bind("SUPER + K", lock, { description = "disable keyboard + touchpad" })

-- touchpad always follows the submap, whatever moved us out of it
hl.on("keybinds.submap", function(name)
    if name ~= SUBMAP then set_pointers(true) end
end)

-- a reload while locked: come back unlocked rather than half-locked
hl.on("config.reloaded", function()
    if hl.get_current_submap() == SUBMAP then unlock() end
end)

-- for hyprctl eval / scripts
InputLock = { lock = lock, unlock = unlock, submap = SUBMAP }
