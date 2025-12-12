import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createState } from "ags";
import { Page, PageId } from "./types";
import { NavigationPill } from "./components/navigationPill";
import { SearchPill } from "./components/searchPill";
import { ContentView } from "./components/contentView";
import { getWallpaperCoordinator } from "../../services/wallpaper";

// Import pages
import { WallpaperPage } from "./pages/wallpaper";
import { SettingsPage } from "./pages/settings";
import { ClipboardPage } from "./pages/clipboard";

// SVG icon paths
const wallpaper_svg = "src/global/assets/svg/navigation/wallpaper.svg";
const settings_svg = "src/global/assets/svg/navigation/settings.svg";
const clipboard_svg = "src/global/assets/svg/navigation/clipboard.svg";
const config_svg = "src/global/assets/svg/navigation/config.svg";
const keybinds_svg = "src/global/assets/svg/navigation/keybinds.svg";
const apps_svg = "src/global/assets/svg/navigation/apps.svg";

/**
 * Lunar Command Center - Unified UI for all Lunar features
 * Single window with tab-based navigation
 */
export default function CommandCenter() {
  const [activePage, setActivePage] = createState<PageId>("wallpaper");
  const [searchVisible, setSearchVisible] = createState(false);
  const [searchQuery, setSearchQuery] = createState("");
  const [isVisible, setIsVisible] = createState(false);

  // Define all pages
  const pages: Page[] = [
    {
      id: "wallpaper",
      label: "Wallpapers",
      icon: wallpaper_svg,
      component: WallpaperPage,
      searchable: true,
      shortcut: "Alt+W"
    },
    {
      id: "clipboard",
      label: "Clipboard",
      icon: clipboard_svg,
      component: ClipboardPage,
      searchable: true,
      shortcut: "Alt+C"
    },
    {
      id: "settings",
      label: "Settings",
      icon: settings_svg,
      component: SettingsPage,
      searchable: false,
      shortcut: "Alt+S"
    },
    // Future pages (uncomment when ready)
    // {
    //   id: "config",
    //   label: "Config",
    //   icon: config_svg,
    //   component: ConfigPage,
    // },
    // {
    //   id: "keybinds",
    //   label: "Keybinds",
    //   icon: keybinds_svg,
    //   component: KeybindsPage,
    // },
    // {
    //   id: "apps",
    //   label: "Apps",
    //   icon: apps_svg,
    //   component: AppsPage,
    // },
  ];

  const handlePageChange = (pageId: PageId) => {
    setActivePage(pageId);
    
    // Show search for searchable pages
    const page = pages.find(p => p.id === pageId);
    setSearchVisible(page?.searchable || false);
    setSearchQuery("");
  };

  const handleKeyPress = (keyval: number, state: number) => {
    const ctrl = (state & Gdk.ModifierType.CONTROL_MASK) !== 0;
    const alt = (state & Gdk.ModifierType.ALT_MASK) !== 0;
    
    // Escape to close
    if (keyval === Gdk.KEY_Escape) {
      setIsVisible(false);
      return true;
    }
    
    // Alt+W/C/S for quick nav
    if (alt) {
      if (keyval === Gdk.KEY_w) { handlePageChange("wallpaper"); return true; }
      if (keyval === Gdk.KEY_c) { handlePageChange("clipboard"); return true; }
      if (keyval === Gdk.KEY_s) { handlePageChange("settings"); return true; }
    }
    
    // Ctrl+F for search
    if (ctrl && keyval === Gdk.KEY_f) {
      setSearchVisible(!searchVisible.get());
      return true;
    }
    
    // Pass to wallpaper coordinator for arrow navigation (only on wallpaper page)
    if (activePage.get() === "wallpaper") {
      const coordinator = getWallpaperCoordinator();
      const controlMod = ctrl;
      return coordinator.handleKeyPress({ key: keyval, controlMod });
    }
    
    return false;
  };

  return (
    <window
      name="command-center"
      visible={isVisible.as(v => v)}
      anchor={Astal.WindowAnchor.CENTER}
      exclusivity={Astal.Exclusivity.IGNORE}
      keymode={Astal.Keymode.ON_DEMAND}
      application={app}
      cssClasses={["command-center-window"]}
    >
      {/* Keyboard handler */}
      <Gtk.EventControllerKey
        propagationPhase={Gtk.PropagationPhase.BUBBLE}
        onKeyPressed={(_controller, keyval, _keycode, state) => 
          handleKeyPress(keyval, state)
        }
      />

      {/* Main layout */}
      <box cssClasses={["command-center-layout"]}>
        {/* Click-outside-to-close overlay */}
        <button
          hexpand
          cssClasses={["overlay-close"]}
          onClicked={() => setIsVisible(false)}
        />

        {/* Center content container */}
        <box
          cssClasses={["command-center-container"]}
          orientation={Gtk.Orientation.VERTICAL}
          valign={Gtk.Align.CENTER}
        >
          {/* Top overlay close */}
          <button
            cssClasses={["overlay-close"]}
            onClicked={() => setIsVisible(false)}
          />

          {/* Main content card */}
          <box
            cssClasses={["command-center-content"]}
            orientation={Gtk.Orientation.VERTICAL}
            spacing={0}
          >
            {/* Content view (takes most space) */}
            <ContentView pages={pages} activePage={activePage.get()} />

            {/* Bottom UI stack */}
            <box
              cssClasses={["command-center-bottom"]}
              orientation={Gtk.Orientation.VERTICAL}
              spacing={8}
            >
              {/* Search pill (when visible) */}
              <SearchPill
    visible={searchVisible.get()}
    onSearch={(query) => {
        setSearchQuery(query);
    }}
    placeholder={`Search ${pages.find(p => p.id === activePage.get())?.label.toLowerCase()}...`}
/>


              {/* Navigation pill */}
              <NavigationPill
    pages={pages}
    activePage={activePage.get()}
    onPageChange={handlePageChange}
    position="bottom"
/>

            </box>
          </box>

          {/* Bottom overlay close */}
          <button
            cssClasses={["overlay-close"]}
            onClicked={() => setIsVisible(false)}
          />
        </box>

        {/* Right overlay close */}
        <button
          hexpand
          cssClasses={["overlay-close"]}
          onClicked={() => setIsVisible(false)}
        />
      </box>
    </window>
  );
}

/**
 * Toggle Command Center visibility
 */
export function toggleCommandCenter() {
  app.get_window("command-center")?.set_visible(
    !app.get_window("command-center")?.get_visible()
  );
}