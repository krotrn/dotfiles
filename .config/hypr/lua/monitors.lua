-- ╔══════════════════════════════════════════════════════════════════╗
-- ║                        MONITORS                                ║
-- ╚══════════════════════════════════════════════════════════════════╝
-- Monitor configuration
-- See: https://wiki.hypr.land/Configuring/Basics/Monitors/

hl.monitor({
    output   = "",         -- empty = all monitors
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})

-- The laptop panel runs at 60 Hz on battery to save power and at its full
-- rate (144 Hz) on mains. bin/battery-saver switches it when the charger
-- is plugged in or pulled out; this picks the right mode when the config loads.
local function on_battery()
    local p = io.popen("busctl get-property org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower OnBattery 2>/dev/null")
    if not p then return false end
    local out = p:read("*a") or ""
    p:close()
    return out:find("true") ~= nil
end

hl.monitor({
    output   = "eDP-1",
    mode     = on_battery() and "1920x1080@60" or "preferred",
    position = "auto",
    scale    = "1",
})
