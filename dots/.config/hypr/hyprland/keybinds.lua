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
hl.bind("SUPER + ALT + mouse_down", hl.dsp.focus({ cycle = "next" }))
hl.bind("SUPER + ALT + mouse_up",   hl.dsp.focus({ cycle = "prev" }))

-- ============================================================================
-- WINDOW MANAGEMENT
-- ============================================================================

-- Close / kill
hl.bind("SUPER + Q",              hl.dsp.window.close())
hl.bind("SUPER + SHIFT + ALT + Q", hl.dsp.exec_cmd("hyprctl kill"))
hl.bind("ALT + F4",               hl.dsp.window.close())

-- Opacity toggle
hl.bind("SUPER + CTRL + O", hl.dsp.exec_cmd("hyprctl setprop activewindow opaque toggle"))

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
hl.bind("ALT + Tab",         hl.dsp.focus({ cycle = "next" }))
hl.bind("ALT + Tab",         hl.dsp.exec_cmd("hyprctl dispatch bringactivetotop"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.focus({ cycle = "prev" }))
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd("hyprctl dispatch bringactivetotop"))
hl.bind("SUPER + Tab",         hl.dsp.focus({ cycle = "next" }))
hl.bind("SUPER + Tab",         hl.dsp.exec_cmd("hyprctl dispatch bringactivetotop"))
hl.bind("SUPER + SHIFT + Tab", hl.dsp.focus({ cycle = "prev" }))
hl.bind("SUPER + SHIFT + Tab", hl.dsp.exec_cmd("hyprctl dispatch bringactivetotop"))

-- Float toggle
hl.bind("SUPER + ALT + space", hl.dsp.exec_cmd(scripts .. "/toggleallfloat.sh"))
hl.bind("SUPER + space",       hl.dsp.window.float({ action = "toggle" }))

-- ============================================================================
-- WORKSPACES
-- ============================================================================

-- Super key taps → workspace number overlay
hl.bind("SUPER + Super_L", hl.dsp.exec_cmd("qs -c lunar ipc call lunar.workspace-numbers down"), { onrelease = true })
hl.bind("SUPER + Super_R", hl.dsp.exec_cmd("qs -c lunar ipc call lunar.workspace-numbers down"), { onrelease = true })

-- Switch workspace (number row  — code:10 = 1, code:19 = 0)
for i = 1, 10 do
    local keycode = "code:" .. (i + 9)  -- code:10 → 1, ..., code:19 → 0
    hl.bind("SUPER + " .. keycode, hl.dsp.exec_cmd(scripts .. "/workspace_action.sh workspace " .. i))
end

-- Switch workspace (numpad)
local numpad_codes = { 87, 88, 89, 83, 84, 85, 79, 80, 81, 90 }
for i, code in ipairs(numpad_codes) do
    hl.bind("SUPER + code:" .. code,
        hl.dsp.exec_cmd(scripts .. "/workspace_action.sh workspace " .. i),
        { numpad = true })
end

-- Move to workspace (number row)
local num_keys = {"1","2","3","4","5","6","7","8","9","0"}
for i, k in ipairs(num_keys) do
    hl.bind("SUPER + SHIFT + " .. k, hl.dsp.exec_cmd(scripts .. "/workspace_action.sh movetoworkspace " .. i))
end

-- Move to workspace silently (numpad)
for i, code in ipairs(numpad_codes) do
    hl.bind("SUPER + SHIFT + code:" .. code,
        hl.dsp.exec_cmd(scripts .. "/workspace_action.sh movetoworkspacesilent " .. i),
        { numpad = true })
end

-- Workspace scrolling (mouse)
hl.bind("SUPER + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("SUPER + SHIFT + mouse_up",   hl.dsp.window.move({ workspace = "r+1" }))
hl.bind("SUPER + ALT + mouse_down",   hl.dsp.window.move({ workspace = "-1" }))
hl.bind("SUPER + ALT + mouse_up",     hl.dsp.window.move({ workspace = "+1" }))

-- Page Up / Down
hl.bind("SUPER + ALT + Page_Down",       hl.dsp.window.move({ workspace = "+1" }))
hl.bind("SUPER + ALT + Page_Up",         hl.dsp.window.move({ workspace = "-1" }))
hl.bind("SUPER + SHIFT + Page_Down",     hl.dsp.window.move({ workspace = "r+1" }))
hl.bind("SUPER + SHIFT + Page_Up",       hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("CTRL + SUPER + SHIFT + right",  hl.dsp.window.move({ workspace = "r+1" }))
hl.bind("CTRL + SUPER + SHIFT + left",   hl.dsp.window.move({ workspace = "r-1" }))

-- ============================================================================
-- SPECIAL WORKSPACE (SCRATCHPAD)
-- ============================================================================
hl.bind("SUPER + S",            hl.dsp.workspace.toggle_special("special"))
hl.bind("SUPER + SHIFT + S",    hl.dsp.window.move({ workspace = "special" }))
hl.bind("CTRL + SUPER + SHIFT + S", hl.dsp.exec_cmd("hyprctl dispatch movetoworkspacesilent special"))

-- ============================================================================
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
hl.bind("CTRL + SUPER + SHIFT + ALT + W", hl.dsp.exec_cmd(OFFICE))

-- ============================================================================
-- SCREENSHOTS
-- ============================================================================
hl.bind("Print",                hl.dsp.exec_cmd(scripts .. "/screenshot.sh full"))
hl.bind("SHIFT + Print",        hl.dsp.exec_cmd(scripts .. "/screenshot.sh area"))
hl.bind("CTRL + Print",         hl.dsp.exec_cmd(scripts .. "/screenshot.sh window"))
hl.bind("ALT + Print",          hl.dsp.exec_cmd(scripts .. "/screenshot.sh edit"))
hl.bind("SUPER + Print",        hl.dsp.exec_cmd(scripts .. "/screenshot.sh record"))
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd(scripts .. "/screenshot.sh record-full"))
hl.bind("SUPER + ALT + Print",  hl.dsp.exec_cmd(scripts .. "/screenshot.sh stop"))
hl.bind("SUPER + R",            hl.dsp.exec_cmd(scripts .. "/screenshot.sh record"))
hl.bind("SUPER + SHIFT + R",    hl.dsp.exec_cmd(scripts .. "/screenshot.sh stop"))

-- ============================================================================
-- WALLPAPER & THEME
-- ============================================================================
hl.bind("SUPER + W",            hl.dsp.exec_cmd(scripts .. "/shell-ui.sh wallpaper"))
hl.bind("SUPER + CTRL + S",     hl.dsp.exec_cmd(scripts .. "/shell-ui.sh settings"))
hl.bind("SUPER + V",            hl.dsp.exec_cmd(scripts .. "/shell-ui.sh clipboard"))
hl.bind("SUPER + CTRL + A",     hl.dsp.exec_cmd(scripts .. "/shell-ui.sh apps"))
hl.bind("SUPER + SHIFT + W",    hl.dsp.exec_cmd(scripts .. "/wallpaper.sh cycle"))
hl.bind("SUPER + CTRL + W",     hl.dsp.exec_cmd(scripts .. "/wallpaper.sh random"))

-- Theme switcher  (note: two binds on SUPER+ALT+W — last one wins at runtime)
hl.bind("SUPER + ALT + W",      hl.dsp.exec_cmd(scripts .. "/wallpaper.sh restore"))
hl.bind("SUPER + ALT + W",      hl.dsp.exec_cmd(scripts .. '/theme-switcher.sh $(zenity --file-selection --title="Select Wallpaper" --file-filter="Images | *.jpg *.jpeg *.png *.webp" 2>/dev/null)'))
hl.bind("SUPER + ALT + T",      hl.dsp.exec_cmd(scripts .. "/theme-switcher.sh --random --preview"))

-- Quickshell restart
hl.bind("SUPER + SHIFT + A",    hl.dsp.exec_cmd(scripts .. "/shell.sh restart"))

-- ============================================================================
-- ROFI
-- ============================================================================
hl.bind("SUPER + CTRL + B",     hl.dsp.exec_cmd("~/.config/rofi/scripts/rofi-launcher-picker.sh"))
hl.bind("SUPER + D",            hl.dsp.exec_cmd("~/.config/rofi/launchers/styles/launcher.sh"))

-- ============================================================================
-- SYSTEM MODS
-- ============================================================================
hl.bind("SUPER + SHIFT + A",    hl.dsp.exec_cmd(scripts .. "/switch-animation.sh"))

-- ============================================================================
-- KITTY QUICK-ACCESS
-- ============================================================================
hl.bind("SUPER + SHIFT + T",      hl.dsp.exec_cmd("kitten quick-access-terminal"))
hl.bind("SUPER + SHIFT + Return", hl.dsp.exec_cmd("kitten quick-access-terminal"))
