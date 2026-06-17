-- Matugen-generated Hyprland Color Configuration (Lua)
-- Generated from wallpaper analysis — LunarHitsNaturally
-- Auto-updated when wallpaper changes. DO NOT EDIT BY HAND.
--
-- Registered in config.toml as:
--   [templates.hyprland-colors-lua]
--   input_path  = "~/.config/matugen/templates/wm/hyprland_colors.lua"
--   output_path = "~/.local/state/lunar/generated/hypr/hyprland/colors.lua"

-- ============================================================================
-- MATERIAL DESIGN 3 COLORS
-- ============================================================================

-- Primary
hl.color("primary",                   "{{ colors.primary.default.hex_stripped }}")
hl.color("on_primary",                "{{ colors.on_primary.default.hex_stripped }}")
hl.color("primary_container",         "{{ colors.primary_container.default.hex_stripped }}")
hl.color("on_primary_container",      "{{ colors.on_primary_container.default.hex_stripped }}")

-- Secondary
hl.color("secondary",                 "{{ colors.secondary.default.hex_stripped }}")
hl.color("on_secondary",              "{{ colors.on_secondary.default.hex_stripped }}")
hl.color("secondary_container",       "{{ colors.secondary_container.default.hex_stripped }}")
hl.color("on_secondary_container",    "{{ colors.on_secondary_container.default.hex_stripped }}")

-- Tertiary
hl.color("tertiary",                  "{{ colors.tertiary.default.hex_stripped }}")
hl.color("on_tertiary",               "{{ colors.on_tertiary.default.hex_stripped }}")
hl.color("tertiary_container",        "{{ colors.tertiary_container.default.hex_stripped }}")
hl.color("on_tertiary_container",     "{{ colors.on_tertiary_container.default.hex_stripped }}")

-- Surface
hl.color("surface",                   "{{ colors.surface.default.hex_stripped }}")
hl.color("on_surface",                "{{ colors.on_surface.default.hex_stripped }}")
hl.color("surface_variant",           "{{ colors.surface_variant.default.hex_stripped }}")
hl.color("on_surface_variant",        "{{ colors.on_surface_variant.default.hex_stripped }}")

-- Background
hl.color("background",                "{{ colors.background.default.hex_stripped }}")
hl.color("on_background",             "{{ colors.on_background.default.hex_stripped }}")

-- Surface containers
hl.color("surface_bright",            "{{ colors.surface_bright.default.hex_stripped }}")
hl.color("surface_container",         "{{ colors.surface_container.default.hex_stripped }}")
hl.color("surface_container_high",    "{{ colors.surface_container_high.default.hex_stripped }}")
hl.color("surface_container_highest", "{{ colors.surface_container_highest.default.hex_stripped }}")
hl.color("surface_container_low",     "{{ colors.surface_container_low.default.hex_stripped }}")
hl.color("surface_container_lowest",  "{{ colors.surface_container_lowest.default.hex_stripped }}")

-- Error
hl.color("error",                     "{{ colors.error.default.hex_stripped }}")
hl.color("on_error",                  "{{ colors.on_error.default.hex_stripped }}")
hl.color("error_container",           "{{ colors.error_container.default.hex_stripped }}")
hl.color("on_error_container",        "{{ colors.on_error_container.default.hex_stripped }}")

-- Outline
hl.color("outline",                   "{{ colors.outline.default.hex_stripped }}")
hl.color("outline_variant",           "{{ colors.outline_variant.default.hex_stripped }}")

-- Inverse
hl.color("inverse_surface",           "{{ colors.inverse_surface.default.hex_stripped }}")
hl.color("inverse_on_surface",        "{{ colors.inverse_on_surface.default.hex_stripped }}")
hl.color("inverse_primary",           "{{ colors.inverse_primary.default.hex_stripped }}")

-- Shadow & Scrim
hl.color("shadow",                    "{{ colors.shadow.default.hex_stripped }}")
hl.color("scrim",                     "{{ colors.scrim.default.hex_stripped }}")

-- ============================================================================
-- RGBA VARIANTS (with alpha channel)
-- ============================================================================

hl.color("border_active_rgba",        "{{ colors.primary.default.hex_stripped }}AA")
hl.color("border_inactive_rgba",      "{{ colors.outline_variant.default.hex_stripped }}AA")
hl.color("border_floating_rgba",      "{{ colors.secondary.default.hex_stripped }}AA")
hl.color("border_urgent_rgba",        "{{ colors.primary.default.hex_stripped }}AA")
hl.color("border_urgent_gradient",    "{{ colors.primary.default.hex_stripped }}77")
hl.color("shadow_rgba",               "{{ colors.shadow.default.hex_stripped }}40")
hl.color("shadow_inactive_rgba",      "{{ colors.shadow.default.hex_stripped }}20")
hl.color("background_rgba",           "{{ colors.background.default.hex_stripped }}FF")
