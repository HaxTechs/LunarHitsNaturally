-- Matugen-generated Hyprland Color Table (Lua)
-- Generated from wallpaper analysis — LunarHitsNaturally
-- Auto-updated when wallpaper changes. DO NOT EDIT BY HAND.
--
-- This file RETURNS a table of color strings. It does not call any hl.*
-- functions itself — there is no hl.color() in the Lua API. Other files
-- require("colors") and use the values directly inside hl.config({...}).
--
-- Registered in config.toml as:
--   [templates.hyprland-colors-lua]
--   input_path  = "~/.config/matugen/templates/wm/hyprland_colors.lua"
--   output_path = "~/.config/hypr/colors.lua"

return {
    -- Primary
    primary                   = "rgb({{ colors.primary.default.hex_stripped }})",
    on_primary                = "rgb({{ colors.on_primary.default.hex_stripped }})",
    primary_container         = "rgb({{ colors.primary_container.default.hex_stripped }})",
    on_primary_container      = "rgb({{ colors.on_primary_container.default.hex_stripped }})",

    -- Secondary
    secondary                 = "rgb({{ colors.secondary.default.hex_stripped }})",
    on_secondary              = "rgb({{ colors.on_secondary.default.hex_stripped }})",
    secondary_container       = "rgb({{ colors.secondary_container.default.hex_stripped }})",
    on_secondary_container    = "rgb({{ colors.on_secondary_container.default.hex_stripped }})",

    -- Tertiary
    tertiary                  = "rgb({{ colors.tertiary.default.hex_stripped }})",
    on_tertiary                = "rgb({{ colors.on_tertiary.default.hex_stripped }})",
    tertiary_container         = "rgb({{ colors.tertiary_container.default.hex_stripped }})",
    on_tertiary_container      = "rgb({{ colors.on_tertiary_container.default.hex_stripped }})",

    -- Surface
    surface                    = "rgb({{ colors.surface.default.hex_stripped }})",
    on_surface                 = "rgb({{ colors.on_surface.default.hex_stripped }})",
    surface_variant            = "rgb({{ colors.surface_variant.default.hex_stripped }})",
    on_surface_variant         = "rgb({{ colors.on_surface_variant.default.hex_stripped }})",

    -- Background
    background                 = "rgb({{ colors.background.default.hex_stripped }})",
    on_background              = "rgb({{ colors.on_background.default.hex_stripped }})",

    -- Surface containers
    surface_bright             = "rgb({{ colors.surface_bright.default.hex_stripped }})",
    surface_container          = "rgb({{ colors.surface_container.default.hex_stripped }})",
    surface_container_high     = "rgb({{ colors.surface_container_high.default.hex_stripped }})",
    surface_container_highest  = "rgb({{ colors.surface_container_highest.default.hex_stripped }})",
    surface_container_low      = "rgb({{ colors.surface_container_low.default.hex_stripped }})",
    surface_container_lowest   = "rgb({{ colors.surface_container_lowest.default.hex_stripped }})",

    -- Error
    error                      = "rgb({{ colors.error.default.hex_stripped }})",
    on_error                   = "rgb({{ colors.on_error.default.hex_stripped }})",
    error_container            = "rgb({{ colors.error_container.default.hex_stripped }})",
    on_error_container         = "rgb({{ colors.on_error_container.default.hex_stripped }})",

    -- Outline
    outline                    = "rgb({{ colors.outline.default.hex_stripped }})",
    outline_variant            = "rgb({{ colors.outline_variant.default.hex_stripped }})",

    -- Inverse
    inverse_surface            = "rgb({{ colors.inverse_surface.default.hex_stripped }})",
    inverse_on_surface         = "rgb({{ colors.inverse_on_surface.default.hex_stripped }})",
    inverse_primary            = "rgb({{ colors.inverse_primary.default.hex_stripped }})",

    -- Shadow & Scrim
    shadow                     = "rgb({{ colors.shadow.default.hex_stripped }})",
    scrim                      = "rgb({{ colors.scrim.default.hex_stripped }})",

    -- RGBA variants (with alpha channel) — note rgba() takes 8 hex digits, not hex+suffix
    border_active_rgba         = "rgba({{ colors.primary.default.hex_stripped }}aa)",
    border_inactive_rgba       = "rgba({{ colors.outline_variant.default.hex_stripped }}aa)",
    border_floating_rgba       = "rgba({{ colors.secondary.default.hex_stripped }}aa)",
    border_urgent_rgba         = "rgba({{ colors.primary.default.hex_stripped }}aa)",
    shadow_rgba                = "rgba({{ colors.shadow.default.hex_stripped }}40)",
    shadow_inactive_rgba       = "rgba({{ colors.shadow.default.hex_stripped }}20)",
    background_rgba            = "rgba({{ colors.background.default.hex_stripped }}ff)",
}
