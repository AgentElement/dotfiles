-- Double monitor scale
hl.monitor({
    output   = "eDP-1",
    mode     = "2880x1920@120",
    position = "auto",
    scale    = 2,
})

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 2,
    bitdepth = 10,
})

-- Aliases
local terminal = "uwsm app -- kitty"
local menu     = "fuzzel --launch-prefix='uwsm app --'"

-- Automount mass storage devices
hl.on("hyprland.start", function()
    hl.exec_cmd("uwsm app -- udiskie")

    -- Launch keyboard remapper
    hl.exec_cmd("uwsm app -- kanata")

    -- Launch bar
    hl.exec_cmd("uwsm app -- waybar")
end)

-- Environment variables
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Scaling for GTK Xwayland programs
hl.env("GDK_SCALE", "2")

-- QT Xwayland applications still must be manually scaled.
-- The following option scales all QT applications, including wayland-native
-- applications.
-- hl.env("QT_SCALE_FACTOR", "2")

hl.config({
    -- https://wiki.hypr.land/configuring/core/config-options/
    general = {
        -- No gaps!
        gaps_in  = 0,
        gaps_out = 0,

        border_size = 1,

        col = {
            -- rgba(57a5e5ee) or rgba(de6d68ee) 45deg
            active_border   = "rgba(57a5e5ee)",
            inactive_border = "rgba(595959aa)",
        },

        -- Enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true,

        -- Require entire screen to be painted before buffer switch
        allow_tearing = false,

        -- Use bspwm-like tiling
        layout = "dwindle",
    },

    -- Let xwayland programs scale themselves
    xwayland = {
        force_zero_scaling = true,
    },

    decoration = {
        -- No rounding around window border
        rounding = 0,

        -- Explicitly disable power-hungry decor
        -- shadow = {
        --     enabled = false,
        -- },
        blur = {
            enabled = false,
        },
    },

    animations = {
        enabled = false,
    },

    -- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/
    dwindle = {
        -- Master switch for pseudotiling. Enabling is bound to mainMod + P in
        -- the keybinds section below
        -- pseudotile = true,

        -- You probably want this
        preserve_split = true,
    },

    -- See https://wiki.hypr.land/configuring/layouts/master-layout/
    master = {
        new_status = "master",
    },

    -- https://wiki.hypr.land/configuring/core/config-options/
    misc = {
        -- Disable anime mascot wallpapers
        force_default_wallpaper = 0,

        -- Disable the random hyprland logo / anime girl background
        disable_hyprland_logo = true,

        -- Disable splash text on the desktop
        disable_splash_rendering = true,

        -- Wait for four missed pings before showing an
        -- "Application not responding" dialog
        anr_missed_pings = 4,
    },

    -- https://wiki.hypr.land/configuring/core/config-options/
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",
        numlock_by_default = false,

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
        },
    },

    -- https://wiki.hypr.land/configuring/extra/gestures/
    cursor = {
        no_warps = true,
    },
})

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/
-- "Smart gaps" / "No gaps when only one window"
hl.workspace_rule({
    workspace = "w[tv1]",
    gaps_out  = 0,
    gaps_in   = 0,
})

hl.workspace_rule({
    workspace = "f[1]",
    gaps_out  = 0,
    gaps_in   = 0,
})

-- Float and move firefox picture-in picture to top right
hl.window_rule({
    name = "windowrule-1",
    match = {
        title = [[^([Pp]icture\-[Ii]n\-[Pp]icture)$]],
        class = [[^(firefox)$]],
    },
    float = true,
    move  = { "((monitor_w*1)-window_w-24)", "48" },
})

-- Float and move qalculate to top right
hl.window_rule({
    name = "windowrule-2",
    match = {
        class = [[^(qalculate\-gtk)$]],
    },
    float = true,
    move  = { "((monitor_w*1)-window_w-8)", "26" },
})

-- Float and move pavucontrol to top right
hl.window_rule({
    name = "windowrule-3",
    match = {
        class = [[^(org\.pulseaudio\.pavucontrol)$]],
    },
    float = true,
    move  = { "((monitor_w*1)-window_w-8)", "26" },
    size  = { "(monitor_w*0.3)", "(monitor_h*0.5)" },
})

-- Float and move blueman-manager to top right
hl.window_rule({
    name = "windowrule-4",
    match = {
        class = [[.*blueman\-manager.*]],
    },
    float = true,
    move  = { "((monitor_w*1)-window_w-8)", "26" },
})

-- Ignore all maximize events from all windows
hl.window_rule({
    name = "windowrule-5",
    match = {
        class = ".*",
    },
    suppress_event = "maximize",
})

-- Disable borders for workspaces with only one window
hl.window_rule({
    name = "windowrule-6",
    match = {
        float     = false,
        workspace = "w[tv1]",
    },
    border_size = 0,
    rounding    = 0,
})

hl.window_rule({
    name = "windowrule-7",
    match = {
        float     = false,
        workspace = "f[1]",
    },
    border_size = 0,
})

hl.window_rule({
    name = "windowrule-8",
    match = {
        float     = false,
        workspace = "f[1]",
    },
    rounding = 0,
})

local mod = "SUPER"

hl.bind(mod .. " + return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + space",  hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + tab",    hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + q",      hl.dsp.window.close())
hl.bind(mod .. " + CTRL + SHIFT + q", hl.dsp.exit())
hl.bind(mod .. " + SHIFT + space",    hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + n", hl.dsp.window.pseudo()) -- dwindle
hl.bind(mod .. " + p", hl.dsp.window.pin())    -- dwindle
-- hl.bind(mod .. " + t", hl.dsp.layout("togglesplit")) -- dwindle

-- Bind vol keys to volume change. wpctl is the pipewire session manager
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 10%+"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 10%-"))
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl position 5+"))
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl position 5-"))

hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"))

-- Bind printscr to screenshot sequence
hl.bind("print", hl.dsp.exec_cmd([[grim -g "$(slurp)" - | swappy -f -]]))

-- Bind mod+c to get the color under the cursor
-- hl.bind(mod .. " + c", hl.dsp.exec_cmd([[grim -g "$(slurp -p)" -t ppm - | magick - -format '%[pixel:p{0,0}]' txt:- | tail -n 1 | grep -Po "#[A-F0-9]+" | wl-copy]]))
hl.bind(mod .. " + c", hl.dsp.exec_cmd("hyprpicker | wl-copy"))

-- Move focus with mod + arrow keys
hl.bind(mod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + j", hl.dsp.focus({ direction = "down" }))

hl.bind(mod .. " + SHIFT + l", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + SHIFT + h", hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + SHIFT + k", hl.dsp.window.move({ direction = "up" }))
hl.bind(mod .. " + SHIFT + j", hl.dsp.window.move({ direction = "down" }))

-- Switch workspaces with mod + [0-9]
-- Move active window to a workspace with mod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + i", hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mod .. " + o", hl.dsp.workspace.move({ monitor = "r" }))

-- Example special workspace (scratchpad)
hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mod + scroll or mod + </>
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mod .. " + comma",      hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mod .. " + period",     hl.dsp.focus({ workspace = "m+1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
