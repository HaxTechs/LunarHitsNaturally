-- ─── General Configuration ────────────────────────────────────────────────────

-- MONITOR fallback (actual monitor rules go in monitors.lua)
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- ─── Gestures ─────────────────────────────────────────────────────────────────
hl.gesture({ fingers = 3, direction = "swipe",      action = "move" })
hl.gesture({ fingers = 3, direction = "pinch",      action = "float" })
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
-- 4-finger vertical kept free while Lunar's Quickshell overview is being rebuilt.

-- ─── Main config blocks ───────────────────────────────────────────────────────
hl.config({
    general = {
        gaps_in            = 4,
        gaps_out           = 5,
        gaps_workspaces    = 50,
        border_size        = 1,
        resize_on_border   = true,
        extend_border_grab_area = 15,
        hover_icon_on_border    = true,
        no_focus_fallback  = true,
        allow_tearing      = true,  -- required for `immediate` windowrule

        snap = {
            enabled      = true,
            window_gap   = 4,
            monitor_gap  = 5,
            respect_gaps = true,
        },
    },

    dwindle = {
        preserve_split  = true,
        smart_split     = false,
        smart_resizing  = false,
    },

    input = {
        kb_layout          = "us",
        numlock_by_default = true,
        repeat_delay       = 250,
        repeat_rate        = 35,
        follow_mouse       = 1,
        off_window_axis_events = 2,

        touchpad = {
            natural_scroll        = true,
            disable_while_typing  = true,
            clickfinger_behavior  = true,
            scroll_factor         = 0.5,
        },
    },

    misc = {
        -- Branding
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,

        -- Performance
        vrr = 0,

        -- DPMS (power saving)
        mouse_move_enables_dpms = true,
        key_press_enables_dpms  = true,

        -- Animations
        animate_manual_resizes      = true,
        animate_mouse_windowdragging = true,

        -- Window behaviour
        enable_swallow    = false,
        swallow_regex     = "(foot|kitty|allacritty|Alacritty)",
        on_focus_under_fullscreen = 1,

        -- Session lock
        allow_session_lock_restore = true,
        session_lock_xray          = true,

        -- Other
        initial_workspace_tracking = false,
        focus_on_activate          = true,
    },

    debug = {
        vfr = true,
    },

    binds = {
        scroll_event_delay          = 0,
        hide_special_on_workspace_change = true,
        movefocus_cycles_fullscreen = true,
    },

    cursor = {
        no_hardware_cursors = true,
        zoom_factor    = 1,
        zoom_rigid     = false,
        hotspot_padding = 1,
    },

    render = {
        direct_scanout = 0,
    },

    gestures = {
        workspace_swipe_distance              = 700,
        workspace_swipe_cancel_ratio          = 0.2,
        workspace_swipe_min_speed_to_force    = 5,
        workspace_swipe_direction_lock        = true,
        workspace_swipe_direction_lock_threshold = 10,
        workspace_swipe_create_new            = true,
    },
})

-- ─── Animations ───────────────────────────────────────────────────────────────
hl.config({ animations = { enabled = true } })

-- Material curves
hl.curve("expressiveFastSpatial",    { type = "bezier", points = { {0.42, 1.67}, {0.21, 0.90} } })
hl.curve("expressiveSlowSpatial",    { type = "bezier", points = { {0.39, 1.29}, {0.35, 0.98} } })
hl.curve("expressiveDefaultSpatial", { type = "bezier", points = { {0.38, 1.21}, {0.22, 1.00} } })
hl.curve("emphasizedDecel",          { type = "bezier", points = { {0.05, 0.7},  {0.1,  1}    } })
hl.curve("emphasizedAccel",          { type = "bezier", points = { {0.3,  0},    {0.8,  0.15} } })
hl.curve("standardDecel",            { type = "bezier", points = { {0,    0},    {0,    1}    } })
hl.curve("menu_decel",               { type = "bezier", points = { {0.1,  1},    {0,    1}    } })
hl.curve("menu_accel",               { type = "bezier", points = { {0.52, 0.03}, {0.72, 0.08} } })

-- Window animations
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3,   bezier = "emphasizedDecel", style = "popin 80%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2,   bezier = "emphasizedDecel", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3,   bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 10,  bezier = "emphasizedDecel" })

-- Special workspace
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 2.8, bezier = "emphasizedDecel", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 1.2, bezier = "emphasizedAccel", style = "slidevert" })

