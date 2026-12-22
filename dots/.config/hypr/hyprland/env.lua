-- ─── Environment Variables ────────────────────────────────────────────────────
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

-- ############ Wayland #############
-- GPU-specific NVIDIA variables (LIBVA_DRIVER_NAME, GBM_BACKEND,
-- __GLX_VENDOR_LIBRARY_NAME, NVD_BACKEND) are auto-generated in `gpu.lua`,
-- ~/.config/environment.d/10-lunar-nvidia.conf, and ~/.profile by install.sh
-- only when an NVIDIA GPU is detected (keeping AMD, Intel, and VMs clean).
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("GDK_BACKEND", "wayland,x11,*")

-- ############ Themes #############
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XDG_MENU_PREFIX", "plasma-")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "16")

-- ############ Input method ##########
-- Uncomment to enable fcitx5:
-- hl.env("QT_IM_MODULE", "fcitx")
-- hl.env("XMODIFIERS", "@im=fcitx")
-- hl.env("SDL_IM_MODULE", "fcitx")
-- hl.env("GLFW_IM_MODULE", "ibus")
-- hl.env("INPUT_METHOD", "fcitx")

-- ######## Tearing #########
-- hl.env("AQ_NO_ATOMIC", "1")

-- ######## Terminal application #########
hl.env("TERMINAL", "kitty -1")
