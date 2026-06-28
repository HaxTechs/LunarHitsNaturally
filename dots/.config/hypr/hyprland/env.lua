-- ─── Environment Variables ────────────────────────────────────────────────────
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

-- ############ Wayland #############
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("GDK_BACKEND", "wayland,x11,*")

-- ############ Themes #############
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XDG_MENU_PREFIX", "plasma-")
hl.env("HYPRCURSOR_THEME", "Capitaine Cursors")
hl.env("HYPRCURSOR_SIZE", "16")
hl.env("WLR_NO_HARDWARE_CURSORS", "1")

-- ############ Input method ##########
-- Uncomment to enable fcitx5:
-- hl.env("QT_IM_MODULE", "fcitx")
-- hl.env("XMODIFIERS", "@im=fcitx")
-- hl.env("SDL_IM_MODULE", "fcitx")
-- hl.env("GLFW_IM_MODULE", "ibus")
-- hl.env("INPUT_METHOD", "fcitx")

-- ######## Tearing #########
-- hl.env("WLR_DRM_NO_ATOMIC", "1")

-- ######## Terminal application #########
hl.env("TERMINAL", "kitty -1")
