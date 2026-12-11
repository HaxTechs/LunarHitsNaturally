-- ─── Autostart ────────────────────────────────────────────────────────────────
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

hl.on("hyprland.start", function()
    -- AWWW wallpaper daemon
    hl.exec_cmd("awww-daemon")

    -- Core authentication & dbus
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("sleep 1 && dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP QT_QPA_PLATFORMTHEME")
    hl.exec_cmd("sleep 1 && systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP QT_QPA_PLATFORMTHEME")

    -- Init wallpaper system
    hl.exec_cmd("~/.config/hypr/hyprland/scripts/init_wallpaper.sh")

    -- Restore last wallpaper
    hl.exec_cmd("sleep 2 && ~/.config/hypr/hyprland/scripts/wallpaper.sh restore")

    -- Quickshell shell (starts after wallpaper colors are ready)
    hl.exec_cmd("sleep 3 && ~/.config/hypr/hyprland/scripts/shell.sh start")

    -- Geoclue agent
    hl.exec_cmd("bash -lc '[ -x ~/.config/hypr/hyprland/scripts/start_geoclue_agent.sh ] && ~/.config/hypr/hyprland/scripts/start_geoclue_agent.sh || true'")

    -- Lock screen & idle
    hl.exec_cmd("hypridle -c ~/.config/hypr/hypridle/hypridle.conf")

    -- Polkit agent for Dolphin and desktop integrations
    hl.exec_cmd("bash -lc '[ -x /usr/lib/polkit-kde-authentication-agent-1 ] && /usr/lib/polkit-kde-authentication-agent-1 || true'")

    -- Hyprland plugins
    hl.exec_cmd("hyprpm reload -n")

    hl.exec_cmd("hyprctl reload")

    -- Audio effects
    hl.exec_cmd("easyeffects --gapplication-service")

    -- Clipboard history
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Cursor theme
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 16")

    -- Input method (uncomment to enable):
    -- hl.exec_cmd("fcitx5")
end)