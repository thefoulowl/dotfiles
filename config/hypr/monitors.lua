-- laptop panel; add externals here, e.g.
--   hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@144", position = "1920x0", scale = 1 })
local panel = { output = "eDP-1", mode = "1920x1200@60", position = "0x0", scale = 1 }
hl.monitor(panel)
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- lid closed: drop the panel (externals keep the session); lid open: restore
hl.bind("switch:on:Lid Switch",  function() hl.monitor({ output = "eDP-1", disabled = true }) end, { locked = true })
hl.bind("switch:off:Lid Switch", function() hl.monitor(panel) end, { locked = true })
