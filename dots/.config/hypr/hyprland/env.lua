-- ─── Environment Variables ────────────────────────────────────────────────────
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

-- ############ Wayland & NVIDIA #############
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
-- Work around nvidia-drm 620.x atomic modeset EINVAL (-22) & simpledrm card0 selection
hl.env("AQ_DRM_DEVICES", "/dev/dri/card1")
hl.env("AQ_NO_ATOMIC", "1")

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
-- (AQ_NO_ATOMIC is enabled above for NVIDIA DRM stability)

-- ######## Terminal application #########
hl.env("TERMINAL", "kitty -1")
