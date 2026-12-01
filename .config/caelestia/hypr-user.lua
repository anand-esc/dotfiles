hl.config({
    input = {
        sensitivity = 0.5,
    },
})

-- Laptop panel: 2880x1800, scaled 1.25x -> 2304x1440 workspace
-- 90 Hz, or 60 Hz in the Power Saver profile (power-mode-watch switches it live)
local function power_saver()
    local f = io.open("/var/lib/power-profiles-daemon/state.ini", "r")
    if not f then return false end
    local s = f:read("*a")
    f:close()
    return s:match("Profile=power%-saver") ~= nil
end

hl.monitor({
    output   = "eDP-1",
    mode     = power_saver() and "2880x1800@60" or "2880x1800@90",
    position = "auto",
    scale    = 1.25,
    -- 10-bit output: the OLED panel is 10-bit; no banding in gradients and blur.
    -- HDR switches on automatically for fullscreen HDR video (render.cm_auto_hdr).
    bitdepth = 10,
})

-- Auto power profile on plug/unplug (performance on AC, balanced on battery)
hl.on("hyprland.start", function()
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/power-mode-watch")
end)

-- Variable refresh rate, fullscreen apps only (video/games): smoother + saves power
hl.config({
    misc = {
        vrr = 2,
    },
})

-- Power button: lock the screen instead of shutting down (only while logged in).
-- Holding the button 4+ s still force-powers-off (hardware); at the login screen it shuts down normally.
hl.bind("XF86PowerOff", hl.dsp.global("caelestia:lock"))
hl.on("hyprland.start", function()
    hl.exec_cmd("systemd-inhibit --what=handle-power-key --who=Hyprland --why='Power button locks the screen' --mode=block sleep infinity")
end)

-- wallfx: wallpaper transitions (outline / pixel colonies) + skewed-card picker
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c wallfx -n -d")
end)
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("qs -c wallfx ipc call picker toggle"))

-- Keep the screen awake while any window is fullscreen (videos, movies, games).
-- Apps' own "keep awake" requests go to org.freedesktop.ScreenSaver, which nothing
-- answers on Hyprland, so the screen could dim/lock mid-video without this.
hl.window_rule({ match = { class = ".*" }, idle_inhibit = "fullscreen" })

-- Black behind everything while the desktop starts: the scheme's surface colour (light with
-- some wallpapers) flashed near-white for ~2 s between the login screen and the wallpaper.
hl.config({
    misc = {
        background_color = "rgb(000000)",
    },
})

-- Desktop widgets (Quickshell): Super+Shift+D opens the widget gallery
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c widgets -n -d")
end)
hl.bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("qs -c widgets ipc call widgets toggle"))

-- Desktop mascot (Quickshell): Super+Shift+P shows/hides her
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c mascot -n -d")
end)
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("qs -c mascot ipc call mascot toggle"))

-- EasyEffects (sound processing for the laptop speakers, "Laptop Speakers" profile)
hl.on("hyprland.start", function()
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/easyeffects-start")
end)

-- Bar: Super+Shift+B pins it (always visible) or lets it auto-hide
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/caelestia-bar-pin toggle"))
