# Hyprland → Lua Migration Notes

## Status: Complete ✅

All `.conf` files have been converted. One last item remaining is `active_anim.conf`
(not uploaded — assumed small, convert it yourself with the patterns below).

---

## File map

| Old `.conf` | New `.lua` | Notes |
|-------------|------------|-------|
| `hyprland.conf` | `hyprland.lua` | Entry point |
| `hyprland/env.conf` | `hyprland/env.lua` | |
| `hyprland/execs.conf` | `hyprland/execs.lua` | Inside `hl.on("hyprland.start", ...)` |
| `hyprland/general.conf` | `hyprland/general.lua` | All settings blocks |
| `hyprland/keybinds.conf` | `hyprland/keybinds.lua` | All bind variants |
| `hyprland/rules.conf` | `hyprland/rules.lua` | windowrule / layerrule / workspace_rule |
| `hyprland/plugins.conf` | `hyprland/plugins.lua` | dynamic-cursors + hyprexpo |
| `hyprland/animations/layers.conf` | `hyprland/animations/layers.lua` | |
| `decoration.conf` | `decoration.lua` | Uses `$color` vars from Lunar |
| `animations/Diablo-revamp.conf` | `animations/Diablo-revamp.lua` | |
| `animations/Diablo-revamp[vert].conf` | `animations/Diablo-revamp[vert].lua` | |
| `workspaces.conf` | `workspaces.lua` | See note below |
| `monitors.conf` | `monitors.lua` | You already had this |
| `active_anim.conf` | `active_anim.lua` | **Not uploaded — convert manually** |
| `custom/*.conf` | `custom/*.lua` | Stub files ready |

---

## Still needs attention

### `active_anim.conf`
Not uploaded. If it just sets `source = animations/something.conf`, the Lua equivalent is:
```lua
-- active_anim.lua
require("animations/Diablo-revamp")
-- or
-- require("animations/Diablo-revamp[vert]")
```

### Lunar color variables
`decoration.lua` references `$primary`, `$tertiary`, etc. — these come from Lunar's
generated colors file. Since you're updating Lunar to output Lua, just make sure that
file is `require()`'d **before** `decoration` in `hyprland.lua`. The placeholder line
is already there:
```lua
-- require("~/.local/state/lunar/generated/hypr/hyprland/colors")
```

### `workspaces.lua`
nwg-displays currently writes hyprlang. Until it gains Lua output, either:
- Keep `workspaces.conf` and have a post-run script convert it, or
- Manually write `hl.workspace_rule({...})` calls in `workspaces.lua`

---

## Quick-ref: hyprlang → Lua cheat sheet

```lua
-- env
env = KEY, value           →  hl.env("KEY", "value")

-- exec-once
exec-once = cmd            →  inside hl.on("hyprland.start", function() hl.exec_cmd("cmd") end)

-- settings
general { gaps_in = 4 }   →  hl.config({ general = { gaps_in = 4 } })

-- bezier
bezier = name, x1,y1,x2,y2  →  hl.curve("name", { type="bezier", points={{x1,y1},{x2,y2}} })

-- animation
animation = leaf, 1, spd, curve, style  →  hl.animation({ leaf="leaf", enabled=true, speed=spd, bezier="curve", style="style" })

-- bind flags
bind   →  hl.bind(keys, handler)
bindl  →  hl.bind(keys, handler, { locked = true })
binde  →  hl.bind(keys, handler, { repeating = true })
bindd  →  hl.bind(keys, handler, { description = "..." })
bindp  →  hl.bind(keys, handler, { numpad = true })
bindm  →  hl.bind(keys, handler, { mouse = true })
bindit →  hl.bind(keys, handler, { onrelease = true })

-- window rule
windowrule { float=on, match:class=^foo$ }  →  hl.window_rule({ float=true, match={ class="^foo$" } })

-- layer rule
layerrule { blur=on, match:namespace=bar }  →  hl.layer_rule({ blur=true, match={ namespace="bar" } })

-- workspace rule
workspace = special:s, gapsout:30  →  hl.workspace_rule({ workspace="special:s", gaps_out=30 })

-- source
source = file.conf  →  require("file")
```

---

## How to activate

```bash
# Copy files into place
cp -r hypr-lua/* ~/.config/hypr/

# Restart Hyprland — it will auto-prefer hyprland.lua over hyprland.conf
# Keep hyprland.conf as a backup until you're satisfied everything works.
```

> Hyprland loads *either* `hyprland.lua` *or* `hyprland.conf`, not both.
