-- ─── Animation Preset Switcher ────────────────────────────────────────────────
-- Add as many presets as you want to the `presets` table.
-- Cycle with SUPER + SHIFT + A — it wraps around automatically.
-- State is persisted to ~/.local/state/hypr/active_anim (just the preset name).

local STATE_FILE = os.getenv("HOME") .. "/.local/state/hypr/active_anim"

-- ─── Shared curves ────────────────────────────────────────────────────────────
-- Define curves used across multiple presets once here.
-- Preset-specific curves go inside their own apply() function.
local function curve_overshot()
    hl.curve("overshot", { type = "bezier", points = { {0.13, 0.99}, {0.29, 1.10} } })
end

local function curve_m3()
    hl.curve("m3-expressive", { type = "bezier", points = { {0.9, 0.9}, {0.1, 1.09} } })
end

-- ─── Preset definitions ───────────────────────────────────────────────────────
-- Each preset has:
--   name    → display name (shown in notify-send)
--   apply() → function that sets curves + animations

local presets = {

    {
        name = "Diablo · slide",
        apply = function()
            curve_overshot()
            hl.curve("wind",    { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.05} } })
            hl.curve("liner",   { type = "bezier", points = { {1, 1},       {1, 1}       } })
            hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "wind",     style = "popin" })
            hl.animation({ leaf = "windowsIn",   enabled = true, speed = 7,  bezier = "overshot", style = "popin" })
            hl.animation({ leaf = "windowsOut",  enabled = true, speed = 15, bezier = "overshot", style = "popin" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = 6,  bezier = "overshot", style = "slide" })
            hl.animation({ leaf = "workspaces",  enabled = true, speed = 7,  bezier = "overshot", style = "slide" })
            hl.animation({ leaf = "border",      enabled = true, speed = 1,  bezier = "liner" })
            hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner",    style = "loop" })
        end,
    },

    {
        name = "Diablo · slidevert",
        apply = function()
            curve_overshot()
            hl.curve("wind",    { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.05} } })
            hl.curve("liner",   { type = "bezier", points = { {1, 1},       {1, 1}       } })
            hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "wind",     style = "popin" })
            hl.animation({ leaf = "windowsIn",   enabled = true, speed = 7,  bezier = "overshot", style = "popin" })
            hl.animation({ leaf = "windowsOut",  enabled = true, speed = 15, bezier = "overshot", style = "popin" })
            hl.animation({ leaf = "windowsMove", enabled = true, speed = 6,  bezier = "overshot", style = "slide" })
            hl.animation({ leaf = "workspaces",  enabled = true, speed = 7,  bezier = "overshot", style = "slidevert" })
            hl.animation({ leaf = "border",      enabled = true, speed = 1,  bezier = "liner" })
            hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner",    style = "loop" })
        end,
    },

    {
        name = "M3 Expressive · fade",
        apply = function()
            curve_m3()
            hl.animation({ leaf = "windows",    enabled = true, speed = 5, bezier = "m3-expressive", style = "slide" })
            hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4, bezier = "m3-expressive", style = "popin 30%" })
            hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "m3-expressive", style = "popin 15%" })
            hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "m3-expressive", style = "slide" })
            hl.animation({ leaf = "layers",     enabled = true, speed = 5, bezier = "m3-expressive", style = "fade" })
        end,
    },

    {
        name = "Material · emphasised",
        apply = function()
            hl.curve("emphasizedDecel", { type = "bezier", points = { {0.05, 0.7}, {0.1, 1} } })
            hl.curve("emphasizedAccel", { type = "bezier", points = { {0.3,  0},   {0.8, 0.15} } })
            hl.animation({ leaf = "windowsIn",           enabled = true, speed = 3,   bezier = "emphasizedDecel", style = "popin 80%" })
            hl.animation({ leaf = "windowsOut",          enabled = true, speed = 2,   bezier = "emphasizedDecel", style = "popin 90%" })
            hl.animation({ leaf = "windowsMove",         enabled = true, speed = 3,   bezier = "emphasizedDecel", style = "slide" })
            hl.animation({ leaf = "workspaces",          enabled = true, speed = 4,   bezier = "emphasizedDecel", style = "slide" })
            hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 2.8, bezier = "emphasizedDecel", style = "slidevert" })
            hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 1.2, bezier = "emphasizedAccel", style = "slidevert" })
        end,
    },

    -- ── Add more presets below ──────────────────────────────────────────────
    -- {
    --     name = "My new preset",
    --     apply = function()
    --         hl.curve("mycurve", { type = "bezier", points = { {0.2, 1}, {0.1, 1} } })
    --         hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "mycurve", style = "slide" })
    --     end,
    -- },
}

-- ─── State helpers ────────────────────────────────────────────────────────────
local function read_state()
    local f = io.open(STATE_FILE, "r")
    if not f then return presets[1].name end
    local s = f:read("*l"); f:close()
    return s
end

local function write_state(name)
    os.execute("mkdir -p " .. os.getenv("HOME") .. "/.local/state/hypr")
    local f = io.open(STATE_FILE, "w")
    if f then f:write(name); f:close() end
end

local function find_preset(name)
    for i, p in ipairs(presets) do
        if p.name == name then return i end
    end
    return 1 -- fallback to first if not found
end

-- ─── Apply on load ────────────────────────────────────────────────────────────
local active_name = read_state()
local active_idx  = find_preset(active_name)
presets[active_idx].apply()

-- ─── Cycle function (called from keybinds.lua) ────────────────────────────────
-- Exposed as a global so keybinds.lua can call anim_cycle()
function anim_cycle()
    local current = read_state()
    local idx     = find_preset(current)
    local next_idx = (idx % #presets) + 1   -- wraps: 1→2→3→…→N→1
    local next    = presets[next_idx]

    write_state(next.name)

    -- Notify so you know which preset just activated
    os.execute(string.format(
        "notify-send -t 2000 -i preferences-desktop '󰠳 Animation' '%s  (%d/%d)'",
        next.name, next_idx, #presets
    ))

    -- Reload config to pick up the new state
    hl.dispatch(hl.dsp.exec_cmd("hyprctl reload"))
end
