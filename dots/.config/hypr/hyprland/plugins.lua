-- ─── Plugin Configuration ─────────────────────────────────────────────────────
-- https://wiki.hypr.land/Plugins/Using-Plugins/
-- https://github.com/VirtCode/hypr-dynamic-cursors


if hl.plugin.dynamic_cursors then
    hl.config({
        plugin = {
            dynamic_cursors = {
                enabled = true,

                -- tilt | rotate | stretch | none
                mode = "rotate",

                -- Minimum angle (degrees) before cursor shape updates.
                -- Lower = smoother, more expensive for hw cursors.
                threshold = 2,

                rotate = {
                    -- length in px of the simulated stick used to rotate the cursor
                    length = 20,
                    -- clockwise offset applied to the angle in degrees (all shapes)
                    offset = 0.0,
                },

                shake = {
                    enabled = true,
                    threshold = 6.0,
                    base      = 4.0,
                    speed     = 4.0,
                    influence = 0.0,
                    limit     = 0.0,
                    timeout   = 2000,
                    effects   = false,
                    ipc       = false,
                },

                hyprcursor = {
                    nearest    = 1,
                    enabled    = true,
                    resolution = -1,
                    fallback   = "clientside",
                },
            },
        },
    })
else
    hl.dispatch(hl.dsp.exec_cmd(
        "notify-send -t 4000 -u critical 'Hyprland' 'dynamic-cursors plugin not loaded — check hyprpm list'"
    ))
end
