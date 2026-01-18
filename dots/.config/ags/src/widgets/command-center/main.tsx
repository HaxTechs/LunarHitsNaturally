import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createState, createComputed } from "ags";
import { Page, PageId } from "./types";
import { NavigationPill } from "./components/navigationPill";
import { SearchPill } from "./components/searchPill";
import { ContentView } from "./components/contentView";
import { getSearchCoordinator, resetSearchCoordinator } from "./components/searchCoordinator";

import { WallpaperPage } from "./pages/wallpaper";
import { SettingsPage } from "./pages/settings";
import { ClipboardPage } from "./pages/clipboard";
import { AppsPage } from "./pages/apps";
import { ColorPreview } from "../wallpaper-picker/components/ColorPreview";

// SVG icon paths
const ICON_PATH = "src/global/assets/svg/navigation";
const wallpaper_svg = `${ICON_PATH}/wallpaper.svg`;
const settings_svg = `${ICON_PATH}/settings.svg`;
const clipboard_svg = `${ICON_PATH}/clipboard.svg`;
const apps_svg = `${ICON_PATH}/apps.svg`;

export default function CommandCenter() {
  const [activePage, setActivePage] = createState<PageId>("wallpaper");
  const [searchQuery, setSearchQuery] = createState("");
  const [isVisible, setIsVisible] = createState(false);
  
  // Get search coordinator singleton
  const searchCoordinator = getSearchCoordinator();

  const pages: Page[] = [
    {
      id: "wallpaper",
      label: "Wallpapers",
      icon: wallpaper_svg,
      component: WallpaperPage,
      searchable: true,
    },
    {
      id: "settings",
      label: "Settings",
      icon: settings_svg,
      component: SettingsPage,
      searchable: false,
    },
    {
      id: "clipboard",
      label: "Clipboard",
      icon: clipboard_svg,
      component: ClipboardPage,
      searchable: true,
    },
    {
      id: "apps",
      label: "Apps",
      icon: apps_svg,
      component: AppsPage,
      searchable: false,
    },
  ];

  const searchVisible = createComputed(() => {
    const pageId = activePage();
    const page = pages.find((p) => p.id === pageId);
    return page?.searchable || false;
  });

  const placeholderText = createComputed(() => {
    const id = activePage();
    const page = pages.find((p) => p.id === id);
    return `Search ${page?.label.toLowerCase() || "items"}...`;
  });

  const handlePageChange = (pageId: PageId) => {
    setActivePage(pageId);
    setSearchQuery("");
    resetSearchCoordinator();
  };

  const handleKeyPress = (keyval: number, state: number) => {
    const ctrl = (state & Gdk.ModifierType.CONTROL_MASK) !== 0;
    const alt = (state & Gdk.ModifierType.ALT_MASK) !== 0;

    // Alt + key shortcuts for page switching
    if (alt) {
      if (keyval === Gdk.KEY_w) {
        handlePageChange("wallpaper");
        return true;
      }
      if (keyval === Gdk.KEY_c) {
        handlePageChange("clipboard");
        return true;
      }
      if (keyval === Gdk.KEY_s) {
        handlePageChange("settings");
        return true;
      }
      if (keyval === Gdk.KEY_a) {
        handlePageChange("apps");
        return true;
      }
    }

    return false;
  };

  return (
    <window
      name="command-center"
      namespace="command-center"
      exclusivity={Astal.Exclusivity.IGNORE}
      keymode={Astal.Keymode.ON_DEMAND}
      application={app}
      cssClasses={["command-center-window"]}
       $={(self) => {
          // ESC key to close
          const keyController = new Gtk.EventControllerKey();
            keyController.connect("key-pressed", (_, keyval) => {
              if (keyval === Gdk.KEY_Escape) {
                self.hide();
                return true;
              }
                return false;
              });
          self.add_controller(keyController);
      }}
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
            <overlay>
              {/* MAIN CHILD */}
              <box cssClasses={["content-view-wrapper"]} vexpand hexpand>
                <ContentView 
                  pages={pages} 
                  activePage={activePage} 
                  searchQuery={searchQuery}
                />
              </box>

              <box
                $type="overlay"
                cssClasses={["bottom-overlay-container"]}
                orientation={Gtk.Orientation.VERTICAL}
                valign={Gtk.Align.END}
                halign={Gtk.Align.CENTER}
                spacing={12}
              >
                {/* Color preview overlay */}
                <box
                  cssClasses={["color-preview-overlay"]}
                  halign={Gtk.Align.CENTER}
                  visible={activePage.as((page) => page === "wallpaper")}
                >
                  <ColorPreview />
                </box>

                {/* Search pill */}
                <box
                  cssClasses={["search-pill-overlay"]}
                  halign={Gtk.Align.CENTER}
                  visible={searchVisible}
                >
                  <SearchPill
                    visible={true}
                    onSearch={(query) => setSearchQuery(query)}
                    placeholder={placeholderText()}
                    coordinator={searchCoordinator}
                  />
                </box>

                {/* Navigation pill */}
                <box
                  cssClasses={["navigation-pill-overlay"]}
                  halign={Gtk.Align.CENTER}
                >
                  <NavigationPill
                    pages={pages}
                    activePage={activePage}
                    onPageChange={handlePageChange}
                  />
                </box>
              </box>
            </overlay>
          </box>

          {/* Bottom overlay close */}
          <button
            cssClasses={["overlay-close"]}
            onClicked={() => setIsVisible(false)}
          />
        </box>

        <button
          hexpand
          cssClasses={["overlay-close"]}
          onClicked={() => setIsVisible(false)}
        />
      </box>
    </window>
  );
}

export function toggleCommandCenter() {
  const win = app.get_window("command-center");
  if (win) {
    win.set_visible(!win.get_visible());
  }
}