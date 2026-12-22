# Lunar Design & Engineering Rules (`rule.md`)

> **Read this before designing, building, or modifying anything in Lunar.**
> Every UI component, Hyprland rule, script, and system integration must obey these rules without exception.

---

## 1. Core Philosophy

1. **Never invent a new design language.**
   Every new widget, popup, pill, window, or page MUST strictly match Lunar's existing Material 3 Expressive aesthetic. Inspect existing modules (`Bar`, `CommandCenter`, `QuickSettings`, `OSD`, `Calculator`, `Screenshot`) before writing a single line of UI.
2. **Omarchy engineering, Lunar aesthetics.**
   We use the cloned Omarchy repository as our battle-tested reference for reliability, edge-case handling, Hyprland/Quickshell architecture, and system scripts — **never** copy Omarchy's visual style raw. Always translate features into Lunar's tokens, typography, and components.
3. **Pentium / 2 GB RAM performance mindset.**
   Every feature must stay fast, lightweight, and rock-solid even on low-end hardware:
   - Prefer event-driven bindings (PipeWire, Hyprland `rawEvent`, D-Bus, IPC) over polling.
   - If polling is unavoidable (e.g., `/proc/stat`, `/proc/meminfo`), keep it lightweight, read directly without spawning heavy subprocesses, and pause/reduce work when hidden.
   - **Never** run animations (`NumberAnimation`, `SequentialAnimation`, shaders) while an item is invisible (`running: root.visible && ...`).
   - Avoid heavy background daemons or unnecessary Python/Node processes when native QML or POSIX/bash tools suffice.

---

## 2. Reference Environment (Omarchy)

- **Local clone path**: `/home/hax/Documents/A-Thingy/os/hypr/references/omarchy` *(MIT License, `omacom/omarchy`)*
- **Keep updated**: `git -C /home/hax/Documents/A-Thingy/os/hypr/references/omarchy pull`
- **Where to look when adapting features**:
  - `shell/` — Omarchy's Quickshell implementation (`shell.qml`, `services/`, `Ui/`, `Commons/`, `plugins/`).
  - `bin/` — Battle-tested shell utilities, launchers, screenshot/recording, theme hooks, and system tools.
  - `config/hypr/` & `default/` — Hyprland configs, window/layer rules, keybinds, and defaults.
  - `install/` & `migrations/` — Arch/system configuration patterns and hardware fixes.
  - `AGENTS.md` — Omarchy's own architecture conventions.

---

## 3. Lunar Visual Design System (Quickshell)

### 3.1 Colors (`theme/Theme.qml`)
- **NEVER hardcode hex colors** (`#ffffff`, `#1e1e2e`, etc.) in QML components.
- Always bind to `Theme.*` so Matugen/wallpaper dynamic theming works everywhere:
  - **Surfaces**: `Theme.background`, `Theme.surface`, `Theme.surfaceContainerLowest`, `Theme.surfaceContainerLow`, `Theme.surfaceContainer`, `Theme.surfaceContainerHigh`, `Theme.surfaceContainerHighest`, `Theme.surfaceRaised`, `Theme.surfaceMuted`.
  - **Foregrounds**: `Theme.surfaceForeground`, `Theme.backgroundForeground`, `Theme.surfaceVariantForeground`.
  - **Accents**: `Theme.primary` / `Theme.primaryContainer`, `Theme.secondary` / `Theme.secondaryContainer`, `Theme.tertiary` / `Theme.tertiaryContainer`, `Theme.error` / `Theme.errorContainer`.
  - **Borders**: `border.width: 1`, `border.color: Qt.alpha(Theme.outlineVariant, 0.32)` to `0.38`.
  - **Glassy pill/card surfaces**: `Qt.alpha(Theme.surfaceContainerHighest, 0.92–0.94)`.

### 3.2 Geometry, Radii & Spacing (`theme/Variables.qml`)
- Always use `Variables.*` instead of arbitrary magic numbers:
  - **Radii**: `radiusXs (5)`, `radiusSm (8)`, `radiusMd (12)`, `radiusLg (14)`, `radiusXl (16)`, `radiusXxl (18)`, `radiusPanel (22)`, `radiusPanelLarge (28)`, `radiusWindow (35)`.
  - **Pills**: `radius: height / 2`.
  - **Spacing**: `spaceXs (4)`, `spaceSm (8)`, `spaceMd (12)`, `spaceLg (16)`, `spaceXl (20)`.
  - **Controls**: `controlHeightSm (30)`, `controlHeightMd (36)`, `controlHeightLg (42)`.

### 3.3 Typography & Icons (`theme/Fonts.qml`, `components/LunarIcon.qml`)
- **UI Text**: `font.family: Fonts.robotoFlexFamily` and `renderType: Text.NativeRendering`.
- **Symbolic Icons**: Always use `LunarIcon` (Material Symbols Rounded via `Fonts.materialSymbolsFamily`).
- **Desktop App Icons (full-color)**:
  - Use `IconImage` with `Quickshell.iconPath(iconName, true)` (boolean `true` returns `""` when missing instead of a broken purple/black checkerboard).
  - Always provide a clean `LunarIcon` Material Symbol fallback when `launchAppIcon.status !== Image.Ready || source === ""`.

### 3.4 Reuse Existing Components (`components/`)
Before creating a new control, reuse Lunar's built-in primitives:
- `LunarIcon`, `LunarButton`, `LunarToggle`, `LunarSlider`, `LunarInput`, `LunarComboBox`, `LunarSpinBox`, `LunarPopup`, `SpringPopup`, `SurfaceFrame`, `InsetChip`, `BarShapeSurface`, `DynamicShape`.

---

## 4. Wayland Layer-Shell, Shadows & Window Modes

1. **NO `RectangularShadow` on blurred `PanelWindow` overlays.**
   Hyprland's layer blur shader blurs any semi-transparent pixels on a layer-shell surface, turning `RectangularShadow` into an ugly blurry slab behind pills (OSD, Screenshot pill, Timer overlay).
   - Keep `PanelWindow` `implicitWidth` and `implicitHeight` tight to the pill surface (no extra transparent padding margins).
2. **Non-interactive overlays** (OSD, launch indicator):
   - `WlrLayershell.layer: WlrLayer.Overlay`
   - `exclusiveZone: 0`
   - `WlrLayershell.keyboardFocus: WlrKeyboardFocus.None`
   - `mask: Region { item: null }` (100% click-through; never steals focus or interrupts gaming/typing).
3. **Interactive floating tools** (e.g., Calculator):
   - Use a standalone draggable `FloatingWindow` paired with Hyprland `float = true, pin = true` window rules so the user can drag it over any window and keep working behind it. Do **not** trap floating utilities in full-screen click-to-dismiss layers.
4. **Animations & Motion**:
   - Popups and overlays should **scale/fade/morph in place** (Fluid Silk / M3 Expressive / Diablo / iOS 26 feel) — never cheap full slide-off-screen animations unless explicitly requested.
   - Keep `dots/.config/hypr/active_anim.lua` and `HyprlandAnimationState.qml` in sync.

---

## 5. Hyprland 0.57+ Lua & Hardware Stability Rules

1. **Native Lua config only** (`dots/.config/hypr/`):
   - Use `hl.config`, `hl.bind`, `hl.window_rule`, `hl.layer_rule`, `hl.workspace_rule`, `hl.monitor`, `hl.env`.
   - Never introduce deprecated config options (e.g. `special_scale_factor` — use `hl.workspace_rule`).
   - Validate every Hyprland change with:
     - `Hyprland --verify-config` $\to$ `config ok`
     - `hyprctl configerrors` $\to$ empty
     - `hyprctl deprecated-config` $\to$ `all good!`
2. **GPU & pre-launch environment variables**:
   - Keep `dots/.config/hypr/hyprland/env.lua` GPU-agnostic so AMD, Intel, and VMs work out of the box.
   - NVIDIA-specific variables (`LIBVA_DRIVER_NAME`, `GBM_BACKEND`, `__GLX_VENDOR_LIBRARY_NAME`, `NVD_BACKEND`) are generated only on NVIDIA hosts by `scripts/modules/graphics.sh` into gitignored `gpu.lua`, `~/.config/environment.d/10-lunar-nvidia.conf`, and `~/.profile`.
   - Do **not** hardcode `AQ_DRM_DEVICES` (e.g. `/dev/dri/card1`) or `AQ_NO_ATOMIC=1` globally — use early KMS (`MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)`) and atomic modesetting instead. If a host ever needs `AQ_DRM_DEVICES`, set it in `custom/env.lua` using `/dev/dri/cardN` (never a `by-path` symlink containing colons).
3. **Singletons & IPC in Quickshell**:
   - Any Singleton referenced from `app/LunarShell.qml` must be registered in **both** `dots/.config/quickshell/lunar/qmldir` and `core/qmldir`.
   - Never name an IPC function `show` (it collides with `qs ipc show`); use `display` / `popup` / `open` / `toggle`.

---

## 6. Workflow & Verification Checklist

1. **Edit in the repo** (`dots/.config/quickshell/lunar/`, `dots/.config/hypr/`, etc.).
2. **Sync Quickshell** to live config:
   ```bash
   rsync -av /home/hax/Documents/A-Thingy/os/hypr/LunarHitsNaturally/dots/.config/quickshell/lunar/ ~/.config/quickshell/lunar/
   ```
3. **Verify before finishing**:
   - Check `qs log -c lunar` for zero QML errors/warnings.
   - For UI changes, capture a `grim` screenshot and visually inspect alignment, padding, contrast, icons, and edge cleanliness.
   - For Hyprland changes, run `hyprctl reload`, `hyprctl configerrors`, and `hyprctl deprecated-config`.
