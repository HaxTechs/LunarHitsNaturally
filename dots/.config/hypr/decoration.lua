-- /* ---- https://github.com/haxtechs/lunarhitsnaturally ---- */
-- Decoration Settings
-- https://wiki.hyprland.org/Configuring/Variables/#decoration

-- NOTE: $primary, $tertiary, $surface_variant, $secondary, $background are
-- color variables injected by Lunar's generated colors file. Make sure that
-- file is loaded before this one in hyprland.lua.

hl.config({
    general = {
        -- Border colors come from your Lunar color theme
        col = {
            active_border   = "$primary",
            inactive_border = "$tertiary",
        },
        border_size             = 2,
        gaps_in                 = 4,
        gaps_out                = 6,
        resize_on_border        = true,
        extend_border_grab_area = 15,
        hover_icon_on_border    = true,
    },

    decoration = {
        rounding       = 18,
        rounding_power = 4.0,

        -- Opacity
        active_opacity     = 0.90,
        inactive_opacity   = 0.75,
        fullscreen_opacity = 1.0,

        -- Dimming
        dim_inactive = true,
        dim_strength = 0.10,
        dim_special  = 0.05,

        shadow = {
            enabled       = true,
            color         = "$surface_variant",
            range         = 4,
            offset        = "0 0",
            render_power  = 3,
            color_inactive = "$secondary",
        },

        blur = {
            enabled            = true,
            size               = 2,
            passes             = 4,
            ignore_opacity     = true,
            new_optimizations  = true,
            special            = true,
            popups             = true,
            popups_ignorealpha = 0.2,
            noise              = 0.04,
            brightness         = 0.95,
            contrast           = 1.0,
            vibrancy           = 0.20,
            vibrancy_darkness  = 0.15,
        },
    },

    misc = {
        background_color          = "$background",
        disable_hyprland_logo     = true,
        disable_splash_rendering  = true,
        force_default_wallpaper   = 0,
        vrr                       = 1,
        focus_on_activate         = true,
        mouse_move_focuses_monitor = true,
        animate_manual_resizes    = true,
        animate_mouse_windowdragging = true,
        disable_autoreload        = true,
    },

    debug = {
        vfr = true,
    },
})
