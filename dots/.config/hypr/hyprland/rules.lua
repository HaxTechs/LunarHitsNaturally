-- ─── Window Rules ─────────────────────────────────────────────────────────────
-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/

-- Uncomment to apply global transparency to all windows:
-- hl.window_rule({ name = "global-opacity", match = { class = ".*" }, opacity = 0.89 })

-- ─── Floating dialogs ─────────────────────────────────────────────────────────
local float_titles = {
    "^(Open File)(.*)$",
    "^(Select a File)(.*)$",
    "^(Open Folder)(.*)$",
    "^(Save As)(.*)$",
    "^(Library)(.*)$",
    "^(File Upload)(.*)$",
    "^(.*)(wants to save)$",
    "^(.*)(wants to open)$",
}
for i, pattern in ipairs(float_titles) do
    hl.window_rule({
        name   = "float-dialog-" .. i,
        float  = true,
        center = true,
        match  = { title = pattern },
    })
end

-- ─── Floating apps ────────────────────────────────────────────────────────────
hl.window_rule({ name = "float-blueberry",    float = true, match = { class = "^(blueberry\\.py)$" } })
hl.window_rule({ name = "float-guifetch",     float = true, match = { class = "^(guifetch)$" } })

hl.window_rule({ name = "float-pavucontrol",          float = true, center = true, size = "monitor_w*0.45 monitor_h*0.6", match = { class = "^(pavucontrol)$" } })
hl.window_rule({ name = "float-pavucontrol-pa",       float = true, center = true, size = "monitor_w*0.45 monitor_h*0.6", match = { class = "^(org.pulseaudio.pavucontrol)$" } })
hl.window_rule({ name = "float-nm-connection-editor", float = true, center = true, size = "monitor_w*0.45 monitor_h*0.6", match = { class = "^(nm-connection-editor)$" } })

hl.window_rule({ name = "float-plasmawindowed", float = true, match = { class = ".*plasmawindowed.*" } })
hl.window_rule({ name = "float-kcm",            float = true, match = { class = "kcm_.*" } })
hl.window_rule({ name = "float-bluedevil",      float = true, match = { class = ".*bluedevilwizard" } })
hl.window_rule({ name = "float-welcome",        float = true, match = { title = ".*Welcome" } })
hl.window_rule({ name = "float-il-settings",    float = true, match = { title = "^(illogical-impulse Settings)$" } })
hl.window_rule({ name = "float-shell-conflicts", float = true, match = { title = ".*Shell conflicts.*" } })

hl.window_rule({
    name   = "float-portal-kde",
    float  = true,
    size   = "monitor_w*0.6 monitor_h*0.65",
    match  = { class = "org.freedesktop.impl.portal.desktop.kde" },
})

hl.window_rule({
    name   = "float-zotero",
    float  = true,
    size   = "monitor_w*0.45 monitor_h*0.6",
    match  = { class = "^(Zotero)$" },
})

-- ─── Fullscreen rules ─────────────────────────────────────────────────────────
hl.window_rule({
    name             = "fullscreen-keep-aspect",
    keep_aspect_ratio = true,
    border_size      = 0,
    match            = { fullscreen = true },
})

hl.window_rule({ name = "fullscreen-mpv", fullscreen = true, match = { class = "^(mpv)$" } })
hl.window_rule({ name = "fullscreen-vlc", fullscreen = true, match = { class = "^(vlc)$" } })

-- ─── Gaming: immediate rendering (no vsync delay) ─────────────────────────────
hl.window_rule({ name = "immediate-steam",     immediate = true, match = { fullscreen = true, class = "^(steam_app).*" } })
hl.window_rule({ name = "immediate-gamescope", immediate = true, match = { fullscreen = true, class = "^(gamescope)$" } })

-- ─── Move / placement ────────────────────────────────────────────────────────
-- kde-material-you-colors spawns a rogue window — banish it off-screen
hl.window_rule({
    name             = "banish-plasma-changeicons",
    float            = true,
    no_initial_focus = true,
    move             = "999999 999999",
    match            = { class = "^(plasma-changeicons)$" },
})

-- Dolphin copy dialog nudge
hl.window_rule({
    name  = "move-dolphin-copy",
    move  = "40 80",
    match = { title = "^(Copying — Dolphin)$" },
})

-- ─── Tiling overrides ─────────────────────────────────────────────────────────
hl.window_rule({ name = "tile-warp", tile = true, match = { class = "^dev\\.warp\\.Warp$" } })

-- ─── Picture-in-Picture ───────────────────────────────────────────────────────
hl.window_rule({
    name             = "pip",
    float            = true,
    keep_aspect_ratio = true,
    move             = "monitor_w*0.73 monitor_h*0.72",
    size             = "monitor_w*0.25 monitor_h*0.25",
    pin              = true,
    match            = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
})

-- ─── Tearing ──────────────────────────────────────────────────────────────────
hl.window_rule({ name = "immediate-exe",       immediate = true, match = { title = ".*\\.exe" } })
hl.window_rule({ name = "immediate-minecraft", immediate = true, match = { title = ".*minecraft.*" } })
hl.window_rule({ name = "immediate-steam-app", immediate = true, match = { class = "^(steam_app).*" } })

-- ─── JetBrains IDEs ───────────────────────────────────────────────────────────
hl.window_rule({
    name             = "jetbrains-focus-fix",
    no_initial_focus = true,
    match            = {
        class  = "^jetbrains-.*$",
        float  = true,
        title  = "^$|^\\s$|^win\\d+$",
    },
})

-- ─── Shadow for floating only ─────────────────────────────────────────────────
hl.window_rule({ name = "no-shadow-tiled", no_shadow = true, match = { float = false } })

-- ─── App-specific opacity ─────────────────────────────────────────────────────

hl.window_rule({ name = "tag-opaque", opacity = "1.0 override", match = { tag = "opaque" } })

-- ─── Workspace rules ──────────────────────────────────────────────────────────
hl.workspace_rule({ workspace = "special:special", gaps_out = 30 })

-- ─── Layer Rules ──────────────────────────────────────────────────────────────
-- See https://wiki.hypr.land/Configuring/Basics/Layer-Rules/

hl.layer_rule({ name = "blur-gtk-layer-shell", blur = true, ignore_alpha = 0,    match = { namespace = "gtk-layer-shell" } })
hl.layer_rule({ name = "blur-launcher",        blur = true, ignore_alpha = 0.5,  match = { namespace = "launcher" } })
hl.layer_rule({ name = "blur-notifications",   blur = true, ignore_alpha = 0.69, match = { namespace = "notifications" } })
hl.layer_rule({ name = "blur-wlogout",         blur = true,                       match = { namespace = "logout_dialog" } })

-- ── Quickshell layer rules ───────────────────────────────────────────────────
hl.layer_rule({ name = "qs-bar-blur",    blur = true, ignore_alpha = 0.2, xray = false, match = { namespace = "quickshell:bar" } })
hl.layer_rule({ name = "qs-bar-anim",   animation = "slide top",                        match = { namespace = "^(quickshell:bar)$" } })
hl.layer_rule({ name = "qs-cc-blur",    blur = true, ignore_alpha = 0.12, xray = false, match = { namespace = "quickshell:command-center" } })
hl.layer_rule({ name = "qs-wosd-blur",  blur = true,                                    match = { namespace = "^(quickshell:wosd)$" } })
hl.layer_rule({ name = "qs-wosd-alpha", ignore_alpha = 0.05,                            match = { namespace = "^(quickshell:wosd)$" } })
hl.layer_rule({ name = "qs-ctx-blur",   blur = true, ignore_alpha = 0.1, xray = false,  match = { namespace = "quickshell:desktop-context" } })
hl.layer_rule({ name = "qs-screenshot-blur", blur = true, ignore_alpha = 0.15, xray = false, match = { namespace = "^(quickshell:screenshot-pill)$" } })
hl.layer_rule({ name = "qs-screenshot-anim", animation = "popin 88%", match = { namespace = "^(quickshell:screenshot-pill)$" } })
hl.layer_rule({ name = "qs-osd-blur", blur = true, ignore_alpha = 0.15, xray = false, match = { namespace = "^(quickshell:osd)$" } })
hl.layer_rule({ name = "qs-osd-anim", animation = "popin 88%", match = { namespace = "^(quickshell:osd)$" } })
hl.window_rule({ name = "satty-float", float = true, center = true, size = "1100 700", match = { class = "com.satty.satty|satty" } })
hl.window_rule({
    name             = "lunar-calculator-float",
    float            = true,
    pin              = true,
    center           = true,
    size             = "340 500",
    border_size      = 0,
    opacity          = "1.0 override 1.0 override",
    match            = { title = "^(Lunar Calculator)$" },
})

-- Generic GTK4 layer shell blur
hl.layer_rule({
    name         = "gtk4-layer-shell",
    blur         = true,       -- blurls = gtk4-layer-shell equivalent
    ignore_alpha = 0,
    no_anim      = true,
    match        = { namespace = "gtk4-layer-shell" },
})