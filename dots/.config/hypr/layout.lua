-- ─── Hyprland Layout System ───────────────────────────────────────────────────
-- Lunar layout engine controller & registry.
-- Supports built-in engines (dwindle, master, scrolling, monocle)
-- and custom Lua layouts (lua:columns, lua:grid).
--
-- State is persisted to ~/.local/state/hypr/active_layout.

local STATE_FILE = os.getenv("HOME") .. "/.local/state/hypr/active_layout"

-- ─── Custom Lua Layout Registrations ──────────────────────────────────────────

-- 1. Columns Layout (Equal vertical strips across workspace)
pcall(hl.layout.register, "columns", {
    recalculate = function(ctx)
        local n = #ctx.targets
        if n == 0 then return end
        for i, target in ipairs(ctx.targets) do
            target:place(ctx:column(i, n))
        end
    end,
    layout_msg = function(ctx, msg)
        return true
    end,
})

-- 2. Grid Layout (Dynamic balanced 2D matrix)
pcall(hl.layout.register, "grid", {
    recalculate = function(ctx)
        local n = #ctx.targets
        if n == 0 then return end
        local cols = math.ceil(math.sqrt(n))
        local rows = math.ceil(n / cols)
        for i, target in ipairs(ctx.targets) do
            target:place(ctx:grid_cell(i, cols, rows))
        end
    end,
    layout_msg = function(ctx, msg)
        return true
    end,
})

-- ─── Layout Engine Configurations ─────────────────────────────────────────────
hl.config({
    dwindle = {
        preserve_split          = true,
        smart_split             = false,
        smart_resizing          = false,
        special_scale_factor    = 0.8,
        split_width_multiplier  = 1.0,
        default_split_ratio     = 1.0,
    },

    master = {
        allow_small_split       = true,
        mfact                   = 0.55,
        orientation             = "left",
        new_status              = "master",
        new_on_top              = false,
        smart_resizing          = false,
        drop_at_cursor          = true,
        special_scale_factor    = 0.8,
    },

    scrolling = {
        column_width             = 0.5,
        fullscreen_on_one_column = false,
        follow_focus             = true,
        direction                = "right",
    },
})

-- ─── Available Layouts Definition ─────────────────────────────────────────────
local layouts = {
    { id = "dwindle",     name = "Dwindle",        subtitle = "BSP Spiral Tiling",       icon = "call_split" },
    { id = "master",      name = "Master & Stack", subtitle = "Master + Slave Stack",     icon = "view_sidebar" },
    { id = "scrolling",   name = "Scrolling",      subtitle = "PaperWM Infinite Tape",   icon = "view_carousel" },
    { id = "monocle",     name = "Monocle",        subtitle = "Single Focused Deck",     icon = "tab" },
    { id = "lua:columns", name = "Columns (Lua)",  subtitle = "Equal Vertical Columns",  icon = "view_week" },
    { id = "lua:grid",    name = "Grid (Lua)",     subtitle = "Balanced Matrix Grid",    icon = "grid_view" },
}

-- ─── State Helpers ────────────────────────────────────────────────────────────
local function read_state()
    local f = io.open(STATE_FILE, "r")
    if not f then return "dwindle" end
    local s = f:read("*l")
    f:close()
    if not s or s == "" then return "dwindle" end
    for _, l in ipairs(layouts) do
        if l.id == s then return s end
    end
    return "dwindle"
end

local function write_state(id)
    os.execute("mkdir -p " .. os.getenv("HOME") .. "/.local/state/hypr")
    local f = io.open(STATE_FILE, "w")
    if f then
        f:write(id)
        f:close()
    end
end

local function find_layout(id)
    for i, l in ipairs(layouts) do
        if l.id == id then return i, l end
    end
    return 1, layouts[1]
end

-- ─── Global Layout API ────────────────────────────────────────────────────────
function layout_get()
    return read_state()
end

function layout_list()
    return layouts
end

function layout_set(id, silent)
    local idx, layout = find_layout(id)
    local target_id = layout.id

    -- Apply via Hyprland Lua config
    hl.config({ general = { layout = target_id } })
    write_state(target_id)

    if not silent then
        os.execute(string.format(
            "notify-send -t 2000 -i preferences-desktop '󰕰 Window Layout' '%s  (%d/%d)'",
            layout.name, idx, #layouts
        ))
    end
    return target_id
end

function layout_cycle()
    local current = read_state()
    local idx = find_layout(current)
    local next_idx = (idx % #layouts) + 1
    local next_layout = layouts[next_idx]
    return layout_set(next_layout.id, false)
end

-- ─── Initialize Active Layout on Load ─────────────────────────────────────────
local initial_layout = read_state()
layout_set(initial_layout, true)
