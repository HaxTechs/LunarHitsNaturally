-- ─── Keybindings ─────────────────────────────────────────────────────────────
-- See https://wiki.hypr.land/Configuring/Basics/Binds/

-- ============================================================================
-- APP LAUNCHERS  (resolve first available binary at bind time)
-- ============================================================================
local scripts = "~/.config/hypr/hyprland/scripts"
local function launcher(...)
    local apps = table.concat({...}, '" "')
    return scripts .. '/launch_first_available.sh "' .. apps .. '"'
end

local TERMINAL    = launcher("${TERMINAL}", "kitty -1", "foot", "alacritty", "wezterm", "konsole", "kgx", "uxterm", "xterm")
local FILEMANAGER = launcher("dolphin", "nautilus", "nemo", "thunar")
local BROWSER     = launcher("google-chrome-stable", "zen-browser", "firefox", "brave", "chromium", "microsoft-edge-stable", "opera", "librewolf")
local EDITOR      = launcher("code", "codium", "cursor", "zed", "zedit", "zeditor", "kate", "gnome-text-editor")
local TEXTEDITOR  = launcher("kate", "gnome-text-editor", "emacs", "Kwrite")
local OFFICE      = launcher("wps", "onlyoffice-desktopeditors", "libreoffice")
local VOLUME      = launcher("pavucontrol-qt", "pavucontrol")
local SETTINGS    = launcher("gnome-control-center", "systemsettings")
local TASKMANAGER = launcher("gnome-system-monitor", "plasma-systemmonitor --page-name Processes", "command -v btop && kitty -1 fish -c btop")

-- ============================================================================
-- MOUSE BINDINGS
-- ============================================================================
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })  -- Move window
hl.bind("SUPER + mouse:274", hl.dsp.window.drag(),   { mouse = true })  -- Move window (alt)
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })  -- Resize window

-- Cycle windows with mouse scroll
hl.bind("SUPER + ALT + mouse_down", hl.dsp.window.cycle_next())
hl.bind("SUPER + ALT + mouse_up",   hl.dsp.window.cycle_next({ next = false }))

-- ============================================================================
-- WINDOW MANAGEMENT
-- ============================================================================

-- Close / kill
hl.bind("SUPER + Q", hl.dsp.exec_cmd(scripts .. "/killCC.sh"))
hl.bind("SUPER + SHIFT + ALT + Q", hl.dsp.exec_cmd("hyprctl kill"))
hl.bind("ALT + F4",               hl.dsp.window.close())

-- Opacity toggle
hl.bind("SUPER + CTRL + O", hl.dsp.window.tag({ tag = "opaque" }))

-- Focus movement
hl.bind("SUPER + left",         hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + right",        hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + up",           hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + down",         hl.dsp.focus({ direction = "down" }))
hl.bind("SUPER + bracketleft",  hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + bracketright", hl.dsp.focus({ direction = "right" }))

-- Move windows
hl.bind("SUPER + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind("SUPER + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind("SUPER + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Split ratio (repeating)
hl.bind("SUPER + semicolon",  hl.dsp.layout("splitratio -0.1"), { repeating = true })
hl.bind("SUPER + apostrophe", hl.dsp.layout("splitratio +0.1"), { repeating = true })

-- Float / fullscreen / positioning
hl.bind("SUPER + ALT + V",    hl.dsp.exec_cmd(scripts .. "/toggleallfloat.sh"))
hl.bind("SUPER + F",          hl.dsp.window.fullscreen({ mode = 1 }))   -- maximize
hl.bind("SUPER + SHIFT + F",  hl.dsp.window.fullscreen({ mode = 0 }))   -- true fullscreen
hl.bind("SUPER + ALT + F",    hl.dsp.exec_cmd("hyprctl dispatch fullscreenstate 0 3")) -- spoof

-- Cycle through windows
hl.bind("ALT + Tab",         hl.dsp.window.cycle_next())
hl.bind("ALT + Tab",         hl.dsp.exec_cmd("hyprctl dispatch bringactivetotop"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({ prev = true }))
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd("hyprctl dispatch bringactivetotop"))
hl.bind("SUPER + Tab",         hl.dsp.window.cycle_next())
hl.bind("SUPER + Tab",         hl.dsp.exec_cmd("hyprctl dispatch bringactivetotop"))
hl.bind("SUPER + SHIFT + Tab", hl.dsp.window.cycle_next({ prev = true }))
hl.bind("SUPER + SHIFT + Tab", hl.dsp.exec_cmd("hyprctl dispatch bringactivetotop"))

-- Float toggle
hl.bind("SUPER + ALT + space", hl.dsp.exec_cmd(scripts .. "/toggleallfloat.sh"))
hl.bind("SUPER + space",       hl.dsp.window.float({ action = "toggle" }))

-- ============================================================================
-- WORKSPACES
-- ============================================================================

-- Workspace number overlay
hl.bind(
    "SUPER + Super_L",
    hl.dsp.exec_cmd("qs -c lunar ipc call lunar.workspace-numbers down"),
    { release = true }
)

hl.bind(
    "SUPER + Super_R",
    hl.dsp.exec_cmd("qs -c lunar ipc call lunar.workspace-numbers down"),
    { release = true }
)

-- Number row
local workspaces = {"1","2","3","4","5","6","7","8","9","0"}

for i, key in ipairs(workspaces) do
    -- Switch workspace
    hl.bind(
        "SUPER + " .. key,
        hl.dsp.focus({ workspace = i })
    )

    -- Move active window
    hl.bind(
        "SUPER + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i })
    )

    -- Peek occupied workspace thumbnail
    hl.bind(
        "SUPER + ALT + " .. key,
        hl.dsp.exec_cmd("qs -c lunar ipc call lunar.workspace-peek peek " .. i)
    )
end

-- Numpad
local numpad = {
    [87] = 1,
    [88] = 2,
    [89] = 3,
    [83] = 4,
    [84] = 5,
    [85] = 6,
    [79] = 7,
    [80] = 8,
    [81] = 9,
    [90] = 10,
}

for code, ws in pairs(numpad) do
    hl.bind(
        "SUPER + code:" .. code,
        hl.dsp.focus({ workspace = ws }),
        { numpad = true }
    )

    hl.bind(
        "SUPER + SHIFT + code:" .. code,
        hl.dsp.window.move({ workspace = ws }),
        { numpad = true }
    )
end

-- ============================================================================
-- WORKSPACE NAVIGATION
-- ============================================================================

-- Previous / next workspace
hl.bind("SUPER + Page_Up",   hl.dsp.focus({ workspace = "r-1" }))
hl.bind("SUPER + Page_Down", hl.dsp.focus({ workspace = "r+1" }))

-- Move active window and follow it
hl.bind("SUPER + SHIFT + Page_Up",   hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("SUPER + SHIFT + Page_Down", hl.dsp.window.move({ workspace = "r+1" }))

-- Vim-style navigation
hl.bind("CTRL + SUPER + left",  hl.dsp.focus({ workspace = "r-1" }))
hl.bind("CTRL + SUPER + right", hl.dsp.focus({ workspace = "r+1" }))

hl.bind("CTRL + SUPER + SHIFT + left",
    hl.dsp.window.move({ workspace = "r-1" }))

hl.bind("CTRL + SUPER + SHIFT + right",
    hl.dsp.window.move({ workspace = "r+1" }))

-- ============================================================================
-- SPECIAL WORKSPACE (SCRATCHPAD)
-- ============================================================================

hl.bind(
    "SUPER + S",
    hl.dsp.workspace.toggle_special("special")
)

hl.bind(
    "SUPER + SHIFT + grave",
    hl.dsp.window.move({ workspace = "special" })
)

hl.bind(
    "CTRL + SUPER + SHIFT + S",
    hl.dsp.exec_cmd(
        "hyprctl dispatch movetoworkspacesilent special"
    )
)

-- ======================================================================
-- SESSION MANAGEMENT
-- ============================================================================
hl.bind("SUPER + L",                      hl.dsp.exec_cmd("loginctl lock-session"),          { description = "Lock" })
hl.bind("SUPER + SHIFT + L",              hl.dsp.exec_cmd("systemctl suspend || loginctl suspend"), { locked = true, description = "Suspend" })
hl.bind("CTRL + SHIFT + ALT + SUPER + Delete", hl.dsp.exec_cmd("systemctl poweroff || loginctl poweroff"), { description = "Shutdown" })

-- ============================================================================
-- MEDIA CONTROLS
-- ============================================================================
hl.bind("SUPER + SHIFT + N",          hl.dsp.exec_cmd(scripts .. "/media-control.sh next"),        { locked = true })
hl.bind("SUPER + SHIFT + B",          hl.dsp.exec_cmd(scripts .. "/media-control.sh previous"),    { locked = true })
hl.bind("SUPER + SHIFT + P",          hl.dsp.exec_cmd(scripts .. "/media-control.sh play-pause"),  { locked = true })
hl.bind("XF86AudioPlay",              hl.dsp.exec_cmd(scripts .. "/media-control.sh play-pause"),  { locked = true })
hl.bind("XF86AudioPause",             hl.dsp.exec_cmd(scripts .. "/media-control.sh play-pause"),  { locked = true })
hl.bind("XF86AudioRaiseVolume",        hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true })
hl.bind("XF86AudioLowerVolume",        hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { locked = true })
hl.bind("XF86AudioMute",               hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true })
hl.bind("XF86AudioMicMute",            hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     { locked = true })
hl.bind("XF86MonBrightnessUp",         hl.dsp.exec_cmd(scripts .. "/brightness-control.sh up 5"),           { locked = true })
hl.bind("XF86MonBrightnessDown",       hl.dsp.exec_cmd(scripts .. "/brightness-control.sh down 5"),         { locked = true })

-- Mouse media controls
hl.bind("SUPER + SHIFT + ALT + mouse:275", hl.dsp.exec_cmd(scripts .. "/media-control.sh previous"), { mouse = true })
hl.bind("SUPER + SHIFT + ALT + mouse:276", hl.dsp.exec_cmd(scripts .. "/media-control.sh next"),     { mouse = true })

-- ============================================================================
-- APPLICATIONS
-- ============================================================================
hl.bind("SUPER + Return",             hl.dsp.exec_cmd(TERMINAL))
hl.bind("SUPER + T",                  hl.dsp.exec_cmd(TERMINAL))
hl.bind("CTRL + ALT + T",             hl.dsp.exec_cmd(TERMINAL))
hl.bind("SUPER + E",                  hl.dsp.exec_cmd(FILEMANAGER))
hl.bind("SUPER + B",                  hl.dsp.exec_cmd(BROWSER))
hl.bind("SUPER + C",                  hl.dsp.exec_cmd(EDITOR))
hl.bind("SUPER + X",                  hl.dsp.exec_cmd(TEXTEDITOR))
hl.bind("CTRL + SUPER + V",           hl.dsp.exec_cmd(VOLUME))
hl.bind("SUPER + I",                  hl.dsp.exec_cmd("XDG_CURRENT_DESKTOP=gnome " .. SETTINGS))
hl.bind("CTRL + SUPER + C",           hl.dsp.exec_cmd(scripts .. "/shell-ui.sh command-center"))
hl.bind("CTRL + SUPER + I",           hl.dsp.exec_cmd(scripts .. "/shell-ui.sh test-panel"))
hl.bind("CTRL + SUPER + G",           hl.dsp.exec_cmd(scripts .. "/shell-ui.sh shape-gallery"))
hl.bind("CTRL + SUPER + H",           hl.dsp.exec_cmd(scripts .. "/shell-ui.sh clock-lab"))
hl.bind("CTRL + SHIFT + Escape",      hl.dsp.exec_cmd(TASKMANAGER))
hl.bind("SUPER + M",                  hl.dsp.exec_cmd(scripts .. "/shell-ui.sh sysmon"), { description = "Toggle Lunar System Monitor" })
hl.bind("SUPER + equal",              hl.dsp.exec_cmd(scripts .. "/shell-ui.sh calculator"), { description = "Toggle Lunar Calculator" })
hl.bind("SUPER + ALT + C",            hl.dsp.exec_cmd(scripts .. "/shell-ui.sh calculator"), { description = "Toggle Lunar Calculator" })
hl.bind("XF86Calculator",             hl.dsp.exec_cmd(scripts .. "/shell-ui.sh calculator"), { description = "Toggle Lunar Calculator" })
hl.bind("CTRL + SUPER + SHIFT + ALT + W", hl.dsp.exec_cmd(OFFICE))

-- ============================================================================
-- SCREENSHOTS & SMART OCR (Lunar Smart Engine)
-- ============================================================================
-- 1. Active Desktop (Current focused monitor only - ideal for keyboards without Print key)
hl.bind("SUPER + P",            hl.dsp.exec_cmd(scripts .. "/screenshot.sh active"), { description = "Screenshot Active Desktop" })
hl.bind("SUPER + Print",        hl.dsp.exec_cmd(scripts .. "/screenshot.sh active"), { description = "Screenshot Active Desktop" })

-- 2. Smart Snipping (Window snap or area drag)
hl.bind("SUPER + SHIFT + S",    hl.dsp.exec_cmd(scripts .. "/screenshot.sh smart"),  { description = "Smart Snipping (Window snap or area drag)" })
hl.bind("Print",                hl.dsp.exec_cmd(scripts .. "/screenshot.sh smart"),  { description = "Smart Snipping (Window snap or area drag)" })

-- 3. Full Desktop (All monitors combined)
hl.bind("SUPER + CTRL + P",     hl.dsp.exec_cmd(scripts .. "/screenshot.sh full"),   { description = "Screenshot All Desktops" })
hl.bind("CTRL + Print",         hl.dsp.exec_cmd(scripts .. "/screenshot.sh full"),   { description = "Screenshot All Desktops" })

-- 4. Instant Smart OCR (Direct text-to-clipboard)
hl.bind("SUPER + SHIFT + T",    hl.dsp.exec_cmd(scripts .. "/screenshot.sh ocr"),    { description = "Instant Smart OCR (Copy text to clipboard)" })

-- 5. Direct Annotation & Markup in Satty
hl.bind("SUPER + ALT + S",      hl.dsp.exec_cmd(scripts .. "/screenshot.sh edit"),   { description = "Annotate / Markup with Satty" })
hl.bind("ALT + Print",          hl.dsp.exec_cmd(scripts .. "/screenshot.sh edit"),   { description = "Annotate / Markup with Satty" })

-- 6. Screen Recording (wf-recorder)
hl.bind("SUPER + R",            hl.dsp.exec_cmd(scripts .. "/screenshot.sh record"), { description = "Toggle Screen Recording" })
hl.bind("SUPER + SHIFT + R",    hl.dsp.exec_cmd(scripts .. "/screenshot.sh stop"),   { description = "Stop Screen Recording" })

-- ============================================================================
-- WALLPAPER & THEME
-- ============================================================================
hl.bind("SUPER + W",            hl.dsp.exec_cmd(scripts .. "/shell-ui.sh wallpaper"))
hl.bind("SUPER + CTRL + S",     hl.dsp.exec_cmd(scripts .. "/shell-ui.sh settings"))
hl.bind("SUPER + V",            hl.dsp.exec_cmd(scripts .. "/shell-ui.sh clipboard"))
hl.bind("SUPER + D",     hl.dsp.exec_cmd(scripts .. "/shell-ui.sh apps"))
hl.bind("SUPER + SHIFT + W",    hl.dsp.exec_cmd(scripts .. "/wallpaper.sh cycle"))
hl.bind("SUPER + CTRL + W",     hl.dsp.exec_cmd(scripts .. "/wallpaper.sh random"))
hl.bind("SUPER + SHIFT + C",    hl.dsp.exec_cmd(scripts .. "/wallpaper.sh pick-color"))

-- Theme switcher  (note: two binds on SUPER+ALT+W — last one wins at runtime)
hl.bind("SUPER + ALT + W",      hl.dsp.exec_cmd(scripts .. "/wallpaper.sh restore"))
hl.bind("SUPER + ALT + W",      hl.dsp.exec_cmd(scripts .. '/theme-switcher.sh $(zenity --file-selection --title="Select Wallpaper" --file-filter="Images | *.jpg *.jpeg *.png *.webp" 2>/dev/null)'))
hl.bind("SUPER + ALT + T",      hl.dsp.exec_cmd(scripts .. "/theme-switcher.sh --random --preview"))

-- Quickshell restart
hl.bind("SUPER + SHIFT + A",    hl.dsp.exec_cmd(scripts .. "/shell.sh restart"))

-- hl.bind("SUPER + CTRL + SHIFT + A",   anim_cycle)
-- ============================================================================
-- ROFI
-- ============================================================================
hl.bind("SUPER + CTRL + B",     hl.dsp.exec_cmd("~/.config/rofi/scripts/rofi-launcher-picker.sh"))
hl.bind("SUPER + SHIFT + D",            hl.dsp.exec_cmd("~/.config/rofi/launchers/styles/launcher.sh"))

-- ============================================================================
-- SYSTEM MODS
-- ============================================================================
hl.bind("SUPER + SHIFT + A",    function() if anim_cycle then anim_cycle() end end, { description = "Cycle animation preset" })
hl.bind("SUPER + ALT + L",      function() if layout_cycle then layout_cycle() end end, { description = "Cycle window layout" })


-- ============================================================================
-- KITTY QUICK-ACCESS
-- ============================================================================
hl.bind("SUPER + SHIFT + Return", hl.dsp.exec_cmd("kitten quick-access-terminal"))

-- CC_SPECIFICS
hl.bind("SUPER + SHIFT + H", hl.dsp.exec_cmd("qs -c lunar ipc call lunar.bar toggleAutoHide"))