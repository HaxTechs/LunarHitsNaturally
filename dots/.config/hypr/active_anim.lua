-- ─── Hyprland Premium Animation System ─────────────────────────────────────────
-- State is persisted to ~/.local/state/hypr/active_anim.
-- Managed seamlessly by Lunar Command Center & Hotkey (SUPER + SHIFT + A).

local STATE_FILE = os.getenv("HOME") .. "/.local/state/hypr/active_anim"

-- Ensure animations are globally active
hl.config({ animations = { enabled = true } })

-- ─── Preset Definitions ───────────────────────────────────────────────────────
local presets = {
    {
        id = "silk",
        name = "Fluid Silk",
        subtitle = "Apple UIKit Spring Physics",
        badge = "Top Pick",
        icon = "water_drop",
        description = "Weighty, organic, velvety deceleration with critically damped settling. Zero cartoon bounce.",
        apply = function()
            hl.curve("silk-fluid", { type = "bezier", points = { {0.16, 1.0}, {0.30, 1.0} } })
            hl.curve("silk-decel", { type = "bezier", points = { {0.05, 0.95}, {0.10, 1.0} } })
            hl.curve("silk-accel", { type = "bezier", points = { {0.30, 0.0}, {0.80, 0.15} } })
            hl.curve("liner",      { type = "bezier", points = { {1.0, 1.0}, {1.0, 1.0} } })

            -- Windows
            hl.animation({ leaf = "windows",     enabled = true, speed = 5.0, bezier = "silk-fluid", style = "popin 90%" })
            hl.animation({ leaf = "windowsIn",   enabled = true, speed = 5.2, bezier = "silk-decel", style = "popin 88%" })
            hl.animation({ leaf = "windowsOut",  enabled = true, speed = 4.2, bezier = "silk-accel", style = "popin 92%" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = 5.0, bezier = "silk-fluid", style = "slide" })

            -- Layer surfaces (Quickshell popups, command center, notifications)
            hl.animation({ leaf = "layers",      enabled = true, speed = 4.5, bezier = "silk-fluid", style = "fade" })
            hl.animation({ leaf = "layersIn",    enabled = true, speed = 4.5, bezier = "silk-decel", style = "popin 90%" })
            hl.animation({ leaf = "layersOut",   enabled = true, speed = 3.8, bezier = "silk-accel", style = "fade" })

            -- Workspaces
            hl.animation({ leaf = "workspaces",          enabled = true, speed = 5.5, bezier = "silk-fluid", style = "slide" })
            hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 4.8, bezier = "silk-decel", style = "slidevert" })
            hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 3.6, bezier = "silk-accel", style = "slidevert" })

            -- Fades & Borders
            hl.animation({ leaf = "fade",        enabled = true, speed = 4.0, bezier = "silk-decel" })
            hl.animation({ leaf = "fadeIn",      enabled = true, speed = 4.0, bezier = "silk-decel" })
            hl.animation({ leaf = "fadeOut",     enabled = true, speed = 3.5, bezier = "silk-accel" })
            hl.animation({ leaf = "fadeSwitch",  enabled = true, speed = 4.0, bezier = "silk-decel" })
            hl.animation({ leaf = "fadeShadow",  enabled = true, speed = 4.0, bezier = "silk-decel" })
            hl.animation({ leaf = "fadeDim",     enabled = true, speed = 4.0, bezier = "silk-decel" })
            hl.animation({ leaf = "fadeLayers",  enabled = true, speed = 4.0, bezier = "silk-decel" })
            hl.animation({ leaf = "border",      enabled = true, speed = 1.0, bezier = "liner" })
            hl.animation({ leaf = "borderangle", enabled = true, speed = 30.0, bezier = "liner", style = "loop" })
        end,
    },

    {
        id = "m3-expressive",
        name = "M3 Expressive",
        subtitle = "Pixel 9 Motion Architecture",
        badge = "Modern",
        icon = "motion_photos_auto",
        description = "Google Material Design motion with a subtle 5% expressive micro-bounce and snappy exit velocity.",
        apply = function()
            hl.curve("m3-spring", { type = "bezier", points = { {0.18, 0.89}, {0.32, 1.05} } })
            hl.curve("m3-decel",  { type = "bezier", points = { {0.05, 0.70}, {0.10, 1.0} } })
            hl.curve("m3-accel",  { type = "bezier", points = { {0.30, 0.0}, {0.80, 0.15} } })
            hl.curve("liner",     { type = "bezier", points = { {1.0, 1.0}, {1.0, 1.0} } })

            -- Windows
            hl.animation({ leaf = "windows",     enabled = true, speed = 4.5, bezier = "m3-spring", style = "slide" })
            hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4.2, bezier = "m3-spring", style = "popin 82%" })
            hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3.2, bezier = "m3-accel",  style = "popin 90%" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.2, bezier = "m3-spring", style = "slide" })

            -- Layers
            hl.animation({ leaf = "layers",      enabled = true, speed = 4.0, bezier = "m3-decel",  style = "fade" })
            hl.animation({ leaf = "layersIn",    enabled = true, speed = 3.8, bezier = "m3-spring", style = "popin 85%" })
            hl.animation({ leaf = "layersOut",   enabled = true, speed = 2.8, bezier = "m3-accel",  style = "fade" })

            -- Workspaces
            hl.animation({ leaf = "workspaces",          enabled = true, speed = 4.8, bezier = "m3-decel", style = "slide" })
            hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 3.8, bezier = "m3-decel", style = "slidevert" })
            hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 2.2, bezier = "m3-accel", style = "slidevert" })

            -- Fades & Borders
            hl.animation({ leaf = "fade",        enabled = true, speed = 3.5, bezier = "m3-decel" })
            hl.animation({ leaf = "fadeIn",      enabled = true, speed = 3.5, bezier = "m3-decel" })
            hl.animation({ leaf = "fadeOut",     enabled = true, speed = 2.8, bezier = "m3-accel" })
            hl.animation({ leaf = "fadeSwitch",  enabled = true, speed = 3.5, bezier = "m3-decel" })
            hl.animation({ leaf = "fadeShadow",  enabled = true, speed = 3.5, bezier = "m3-decel" })
            hl.animation({ leaf = "fadeDim",     enabled = true, speed = 3.5, bezier = "m3-decel" })
            hl.animation({ leaf = "fadeLayers",  enabled = true, speed = 3.5, bezier = "m3-decel" })
            hl.animation({ leaf = "border",      enabled = true, speed = 1.0, bezier = "liner" })
            hl.animation({ leaf = "borderangle", enabled = true, speed = 30.0, bezier = "liner", style = "loop" })
        end,
    },

    {
        id = "bloom",
        name = "Bloom",
        subtitle = "Cinematic Quintic Motion",
        badge = "144Hz+",
        icon = "flare",
        description = "Grand, deliberate ease-out-quint curves where windows bloom smoothly from 78% scale. Built for high-refresh screens.",
        apply = function()
            hl.curve("bloom-ease", { type = "bezier", points = { {0.19, 1.0}, {0.22, 1.0} } })
            hl.curve("bloom-exit", { type = "bezier", points = { {0.25, 1.0}, {0.50, 1.0} } })
            hl.curve("liner",      { type = "bezier", points = { {1.0, 1.0}, {1.0, 1.0} } })

            -- Windows
            hl.animation({ leaf = "windows",     enabled = true, speed = 6.2, bezier = "bloom-ease", style = "popin 78%" })
            hl.animation({ leaf = "windowsIn",   enabled = true, speed = 6.0, bezier = "bloom-ease", style = "popin 80%" })
            hl.animation({ leaf = "windowsOut",  enabled = true, speed = 4.2, bezier = "bloom-exit", style = "popin 86%" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = 5.8, bezier = "bloom-ease", style = "slide" })

            -- Layers
            hl.animation({ leaf = "layers",      enabled = true, speed = 5.2, bezier = "bloom-ease", style = "fade" })
            hl.animation({ leaf = "layersIn",    enabled = true, speed = 5.2, bezier = "bloom-ease", style = "popin 82%" })
            hl.animation({ leaf = "layersOut",   enabled = true, speed = 3.8, bezier = "bloom-exit", style = "fade" })

            -- Workspaces
            hl.animation({ leaf = "workspaces",          enabled = true, speed = 6.2, bezier = "bloom-ease", style = "slide" })
            hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 5.5, bezier = "bloom-ease", style = "slidevert" })
            hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 3.8, bezier = "bloom-exit", style = "slidevert" })

            -- Fades & Borders
            hl.animation({ leaf = "fade",        enabled = true, speed = 4.8, bezier = "bloom-ease" })
            hl.animation({ leaf = "fadeIn",      enabled = true, speed = 4.8, bezier = "bloom-ease" })
            hl.animation({ leaf = "fadeOut",     enabled = true, speed = 3.8, bezier = "bloom-exit" })
            hl.animation({ leaf = "fadeSwitch",  enabled = true, speed = 4.8, bezier = "bloom-ease" })
            hl.animation({ leaf = "fadeShadow",  enabled = true, speed = 4.8, bezier = "bloom-ease" })
            hl.animation({ leaf = "fadeDim",     enabled = true, speed = 4.8, bezier = "bloom-ease" })
            hl.animation({ leaf = "fadeLayers",  enabled = true, speed = 4.8, bezier = "bloom-ease" })
            hl.animation({ leaf = "border",      enabled = true, speed = 1.0, bezier = "liner" })
            hl.animation({ leaf = "borderangle", enabled = true, speed = 30.0, bezier = "liner", style = "loop" })
        end,
    },

    {
        id = "hyper",
        name = "Hyper Glide",
        subtitle = "Ultra-Fast Low Latency",
        badge = "Snappy",
        icon = "bolt",
        description = "Razor-sharp, sub-250ms transitions designed for rapid multitasking and maximum competitive responsiveness.",
        apply = function()
            hl.curve("hyper-curve", { type = "bezier", points = { {0.10, 1.0}, {0.10, 1.0} } })
            hl.curve("liner",       { type = "bezier", points = { {1.0, 1.0}, {1.0, 1.0} } })

            -- Windows
            hl.animation({ leaf = "windows",     enabled = true, speed = 2.8, bezier = "hyper-curve", style = "popin 92%" })
            hl.animation({ leaf = "windowsIn",   enabled = true, speed = 2.6, bezier = "hyper-curve", style = "popin 92%" })
            hl.animation({ leaf = "windowsOut",  enabled = true, speed = 1.8, bezier = "hyper-curve", style = "popin 95%" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = 2.4, bezier = "hyper-curve", style = "slide" })

            -- Layers
            hl.animation({ leaf = "layers",      enabled = true, speed = 2.4, bezier = "hyper-curve", style = "fade" })
            hl.animation({ leaf = "layersIn",    enabled = true, speed = 2.2, bezier = "hyper-curve", style = "popin 92%" })
            hl.animation({ leaf = "layersOut",   enabled = true, speed = 1.6, bezier = "hyper-curve", style = "fade" })

            -- Workspaces
            hl.animation({ leaf = "workspaces",          enabled = true, speed = 3.0, bezier = "hyper-curve", style = "slide" })
            hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 2.5, bezier = "hyper-curve", style = "slidevert" })
            hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 1.8, bezier = "hyper-curve", style = "slidevert" })

            -- Fades & Borders
            hl.animation({ leaf = "fade",        enabled = true, speed = 2.0, bezier = "hyper-curve" })
            hl.animation({ leaf = "fadeIn",      enabled = true, speed = 2.0, bezier = "hyper-curve" })
            hl.animation({ leaf = "fadeOut",     enabled = true, speed = 1.6, bezier = "hyper-curve" })
            hl.animation({ leaf = "fadeSwitch",  enabled = true, speed = 2.0, bezier = "hyper-curve" })
            hl.animation({ leaf = "fadeShadow",  enabled = true, speed = 2.0, bezier = "hyper-curve" })
            hl.animation({ leaf = "fadeDim",     enabled = true, speed = 2.0, bezier = "hyper-curve" })
            hl.animation({ leaf = "fadeLayers",  enabled = true, speed = 2.0, bezier = "hyper-curve" })
            hl.animation({ leaf = "border",      enabled = true, speed = 1.0, bezier = "liner" })
            hl.animation({ leaf = "borderangle", enabled = true, speed = 30.0, bezier = "liner", style = "loop" })
        end,
    },

    {
        id = "diablo",
        name = "Diablo Slide",
        subtitle = "Classic Bouncy Profile",
        badge = "Classic",
        icon = "local_fire_department",
        description = "The legacy Diablo-revamp curves with high overshoot bounce on window popin and slide.",
        apply = function()
            hl.curve("default",  { type = "bezier", points = { {0.05, 0.90}, {0.10, 1.05} } })
            hl.curve("wind",     { type = "bezier", points = { {0.05, 0.90}, {0.10, 1.05} } })
            hl.curve("overshot", { type = "bezier", points = { {0.13, 0.99}, {0.29, 1.10} } })
            hl.curve("liner",    { type = "bezier", points = { {1.0, 1.0}, {1.0, 1.0} } })

            hl.animation({ leaf = "windows",     enabled = true, speed = 7.0, bezier = "wind",     style = "popin" })
            hl.animation({ leaf = "windowsIn",   enabled = true, speed = 7.0, bezier = "overshot", style = "popin" })
            hl.animation({ leaf = "windowsOut",  enabled = true, speed = 15.0, bezier = "overshot", style = "popin" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = 6.0, bezier = "overshot", style = "slide" })

            hl.animation({ leaf = "layers",      enabled = true, speed = 5.0, bezier = "default",  style = "popin" })
            hl.animation({ leaf = "fadeIn",      enabled = true, speed = 10.0, bezier = "default" })
            hl.animation({ leaf = "fadeOut",     enabled = true, speed = 10.0, bezier = "default" })
            hl.animation({ leaf = "fadeSwitch",  enabled = true, speed = 10.0, bezier = "default" })
            hl.animation({ leaf = "fadeShadow",  enabled = true, speed = 10.0, bezier = "default" })
            hl.animation({ leaf = "fadeDim",     enabled = true, speed = 10.0, bezier = "default" })
            hl.animation({ leaf = "fadeLayers",  enabled = true, speed = 10.0, bezier = "default" })
            hl.animation({ leaf = "workspaces",  enabled = true, speed = 7.0, bezier = "overshot", style = "slide" })
            hl.animation({ leaf = "border",      enabled = true, speed = 1.0, bezier = "liner" })
            hl.animation({ leaf = "borderangle", enabled = true, speed = 30.0, bezier = "liner",   style = "loop" })
        end,
    },
}

-- ─── State Management ─────────────────────────────────────────────────────────
local function read_state()
    local f = io.open(STATE_FILE, "r")
    if not f then return "silk" end
    local s = f:read("*l")
    f:close()
    if not s or s == "" then return "silk" end
    return s:gsub("%s+", "")
end

local function write_state(id)
    os.execute("mkdir -p " .. os.getenv("HOME") .. "/.local/state/hypr")
    local f = io.open(STATE_FILE, "w")
    if f then
        f:write(id .. "\n")
        f:close()
    end
end

local function find_preset(id)
    for i, p in ipairs(presets) do
        if p.id == id or p.name == id then return i end
    end
    return 1
end

-- ─── Global Lua Interface ─────────────────────────────────────────────────────
function anim_get()
    return read_state()
end

function anim_set(target_id)
    local idx = find_preset(target_id)
    local p = presets[idx]
    if not p then return false end

    p.apply()
    write_state(p.id)
    return true
end

function anim_cycle()
    local current = read_state()
    local idx = find_preset(current)
    local next_idx = (idx % #presets) + 1
    local next_p = presets[next_idx]

    next_p.apply()
    write_state(next_p.id)

    os.execute(string.format(
        "notify-send -t 2000 -i preferences-desktop 'Motion Engine' '%s — %s (%d/%d)' 2>/dev/null || true",
        next_p.name, next_p.subtitle, next_idx, #presets
    ))
    return next_p.id
end

-- ─── Initialize on Startup ───────────────────────────────────────────────────
local initial_id = read_state()
local initial_idx = find_preset(initial_id)
presets[initial_idx].apply()
write_state(presets[initial_idx].id)
