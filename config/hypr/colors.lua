-- palette (ARGB numbers for hl.config, rgba() strings where a string is expected).
-- waybar/rofi/foot/mako/gtk repeat the same hex; `grep -r e0a030` finds every accent use.
C = {
    bg       = "0b0c0e",
    bg1      = "131417",
    bg2      = "1c1e22",
    edge     = "2a2d33",
    fg       = "d6d3c9",
    dim      = "7d7a72",
    amber    = "e0a030",
    amberdim = "a67320",
    red      = "c8452e",
    olive    = "8a9a5b",
    steel    = "6e8ca0",
}
function C.rgba(hex, a) return "rgba(" .. hex .. (a or "ff") .. ")" end
