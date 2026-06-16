-- ─── Layer Animations ─────────────────────────────────────────────────────────
-- Shared bezier used by Quickshell layer-shell animations

hl.curve("m3-expressive", { type = "bezier", points = { {0.9, 0.9}, {0.1, 1.09} } })

-- Layer-shell (Quickshell)
hl.animation({ leaf = "layers",    enabled = true, speed = 5, bezier = "m3-expressive", style = "fade" })
hl.animation({ leaf = "layersIn",  enabled = true, speed = 5, bezier = "m3-expressive", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 4, bezier = "m3-expressive", style = "fade" })

-- Windows
hl.animation({ leaf = "windows",    enabled = true, speed = 5, bezier = "m3-expressive", style = "slide" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4, bezier = "m3-expressive", style = "popin 30%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "m3-expressive", style = "popin 15%" })

-- Fades
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "m3-expressive" })
hl.animation({ leaf = "fadeIn",     enabled = true, speed = 4, bezier = "m3-expressive" })
hl.animation({ leaf = "fadeOut",    enabled = true, speed = 4, bezier = "m3-expressive" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 4, bezier = "m3-expressive" })

-- Workspaces
hl.animation({ leaf = "workspaces",       enabled = true, speed = 6, bezier = "m3-expressive", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 6, bezier = "m3-expressive", style = "slide" })
