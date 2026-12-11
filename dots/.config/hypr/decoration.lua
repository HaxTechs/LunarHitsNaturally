-- /* ---- https://github.com/haxtechs/lunarhitsnaturally ---- */
-- Decoration Settings
-- https://wiki.hypr.land/Configuring/Basics/Variables/

-- Pull in the Lunar/matugen-generated color table (with safe defaults if missing).
-- colors.lua returns a plain Lua table (no hl.color() — that doesn't exist).
local ok_colors, colors = pcall(require, "colors")
if not ok_colors or type(colors) ~= "table" then
    colors = {
        primary         = "rgb(deb8f7)",
        secondary       = "rgb(d1c1d9)",
        tertiary        = "rgb(f4b7bb)",
        surface_variant = "rgb(4b454d)",
        background      = "rgb(161217)",
    }
end

hl.config({
    general = {
        col = {
            active_border   = colors.primary,
          inactive_border = colors.tertiary,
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
            enabled        = true,
          color          = colors.surface_variant,
          color_inactive = colors.secondary,
          range          = 4,
          offset         = "0 0",
          render_power   = 3,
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
        background_color             = colors.background,
        disable_hyprland_logo        = true,
        disable_splash_rendering     = true,
        force_default_wallpaper      = 0,
            vrr                          = 1,
          focus_on_activate            = true,
          mouse_move_focuses_monitor   = true,
          animate_manual_resizes       = true,
          animate_mouse_windowdragging = true,
          disable_autoreload           = true,
    },

    debug = {
        vfr = true,
    },
})
