import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createBinding, With } from "ags";
import { getWallpaperCoordinator } from "../../services/wallpaper";
import { PickerTabs } from "./components/pickerTabs";
import { SearchBar } from "./components/SearchBar";
import { WallpaperGrid } from "./components/pickerGrid";
import { ColorPreview } from "./components/ColorPreview";
import Adw from "gi://Adw?version=1";
import { Icon } from "../../global/components/Icon";

const close_svg = "src/global/assets/svg/wallpaper-picker/close.svg";

/**
 * WallpaperPicker - Main window (Phase 2: Tabs + Bottom Color Preview)
 */
export default function WallpaperPicker() {
  const coordinator = getWallpaperCoordinator();

  return (
    <window
      name="wallpaper-picker"
      visible={createBinding(coordinator, "isVisible")}
      anchor={Astal.WindowAnchor.CENTER}
      exclusivity={Astal.Exclusivity.IGNORE}
      keymode={Astal.Keymode.ON_DEMAND}
      application={app}
      cssClasses={["wallpaper-picker-window"]}
      $={(self) => {
        coordinator.window = self;
      }}
      onNotifyVisible={({ visible }) => {
        if (!visible) {
          coordinator.clearSearch();
        }
      }}
    >
      {/* Keyboard handler */}
      <Gtk.EventControllerKey
        propagationPhase={Gtk.PropagationPhase.BUBBLE}
        onKeyPressed={(_controller, keyval, _keycode, state) => {
          const controlMod = (state & Gdk.ModifierType.CONTROL_MASK) !== 0;
          return coordinator.handleKeyPress({
            key: keyval,
            controlMod,
          });
        }}
      />

      {/* Main layout with click-outside-to-close */}
      <PickerLayout onClickOutside={() => coordinator.hide()}>
        <box
          cssClasses={["picker-content"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={12}
        >
          {/* Header with Tabs */}
          <box cssClasses={["picker-header"]} spacing={12}>
            {/* Tabs on the left */}
            <PickerTabs 
              onTabChange={(tab) => {
                // TODO: Handle clipboard tab when implemented
                if (tab === "clipboard") {
                  console.log("Clipboard not implemented yet");
                }
              }} 
            />
            
            {/* Spacer */}
            <box hexpand />
            
            {/* Close button */}
            <button
              cssClasses={["picker-close-btn"]}
              onClicked={() => coordinator.hide()}
              tooltipText="Close (Esc)"
            >
            <Icon icon={close_svg} size={24} cssClasses={["close-btn"]} />
            </button>
          </box>

          {/* Search bar */}
          <SearchBar coordinator={coordinator} />

          {/* Error message */}
          <box
            cssClasses={["error-banner"]}
            spacing={8}
            visible={createBinding(coordinator, "errorMessage").as(e => e !== "")}
          >
            <label cssClasses={["material-icon"]} label="error" />
            <label 
              cssClasses={["error-text"]} 
              label={createBinding(coordinator, "errorMessage")} 
              wrap 
            />
          </box>

          {/* Loading or grid */}
          <box vexpand>
            <With value={createBinding(coordinator, "isLoading")}>
              {(loading) =>
                loading ? (
                  <box
                    cssClasses={["loading-state"]}
                    orientation={Gtk.Orientation.VERTICAL}
                    spacing={16}
                    vexpand
                    halign={Gtk.Align.CENTER}
                    valign={Gtk.Align.CENTER}
                  >
                    <Adw.Spinner />
                    <label cssClasses={["loading-text"]} label="Scanning wallpapers..." />
                  </box>
                ) : (
                  <WallpaperGrid coordinator={coordinator} />
                )
              }
            </With>
          </box>

          {/* Color Preview */}
          <ColorPreview coordinator={coordinator} />

          {/* Footer */}
          <box cssClasses={["picker-footer"]} spacing={8}>
            <label
              cssClasses={["picker-help"]}
              label="↑↓←→ or hjkl • Enter to apply • Esc to close"
              hexpand
            />
          </box>
        </box>
      </PickerLayout>
    </window>
  );
}

/**
 * Layout wrapper with click-outside handling
 */
interface PickerLayoutProps {
  children: JSX.Element;
  onClickOutside: () => void;
}

function PickerLayout({ children, onClickOutside }: PickerLayoutProps) {
  return (
    <Adw.Clamp maximumSize={900}>
      <box>
        {/* Left spacer (clickable to close) */}
        <button
          hexpand
          cssClasses={["invisible-close"]}
          onClicked={onClickOutside}
        />

        {/* Main content */}
        <box orientation={Gtk.Orientation.VERTICAL} valign={Gtk.Align.CENTER}>
          <button cssClasses={["invisible-close"]} onClicked={onClickOutside} />
          {children}
          <button cssClasses={["invisible-close"]} onClicked={onClickOutside} />
        </box>

        {/* Right spacer (clickable to close) */}
        <button
          hexpand
          cssClasses={["invisible-close"]}
          onClicked={onClickOutside}
        />
      </box>
    </Adw.Clamp>
  );
}