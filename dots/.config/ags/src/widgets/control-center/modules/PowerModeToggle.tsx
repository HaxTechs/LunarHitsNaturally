import { Gtk } from "ags/gtk4";
import { createBinding, createState, onCleanup } from "ags";
import PowerProfiles from "gi://AstalPowerProfiles";
import app from "ags/gtk4/app";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/Qs";
const saver_svg = `${ICON_PATH}/saver.svg`;
const balance_svg = `${ICON_PATH}/balance.svg`;
const performance_svg = `${ICON_PATH}/performance.svg`; 

export function PowerModeToggle() {
  const powerProfiles = PowerProfiles.get_default();
  const [isExpanded, setIsExpanded] = createState(false);

  // Get profiles using the method call
  const profilesList = powerProfiles.get_profiles();

  const getProfileIcon = (profile: string) => {
    switch (profile) {
      case "power-saver":
        return saver_svg;
      case "balanced":
        return balance_svg;
      case "performance":
        return performance_svg;
      default:
        return balance_svg;
    }
  };

  const formatProfileName = (name: string) => {
    return name
      .split("-")
      .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
      .join(" ");
  };

  // Get current active profile
  const activeProfile = createBinding(powerProfiles, "activeProfile");

  return (
    <box 
    cssClasses={["power-mode-toggle"]} 
    orientation={Gtk.Orientation.VERTICAL}
    >
      
      {/* Toggle Button */}
      <button
      vexpand
      hexpand
        cssClasses={["quick-toggle"]}
        onClicked={() => setIsExpanded((prev) => !prev)}
        tooltipText={activeProfile.as(
          (profile) => `Power Mode: ${formatProfileName(profile)}`
        )}
      >
        <box cssClasses={["container-2deco"]}
        hexpand
        vexpand
        >
        <box  
               halign={Gtk.Align.CENTER}
      valign={Gtk.Align.CENTER}
      hexpand 
      vexpand
      cssClasses={["content-container"]}
       orientation={Gtk.Orientation.HORIZONTAL}
       spacing={8}
      >
          {/* Icon */}
          <Icon
            icon={activeProfile.as(getProfileIcon)}
            size={24}
            cssClasses={["toggle-icon"]}
          />
          
          {/* Label */}
          <label
            label={activeProfile.as((profile) => {
              // Short label for the button
              switch (profile) {
                case "power-saver":
                  return "Saver";
                case "balanced":
                  return "Balanced";
                case "performance":
                  return "Perf";
                default:
                  return "Power";
              }
            })}
            cssClasses={["toggle-label"]}
          />
        </box>
        </box>
      </button>
      

      {/* Expandable Profile Selector */}
      <revealer
        transitionType={Gtk.RevealerTransitionType.SLIDE_DOWN}
        transitionDuration={200}
        revealChild={isExpanded}
        $={() => {
          const windowListener = app.connect("window-toggled", (_, window) => {
            if (
              window.name === "system-menu" &&
              !window.visible &&
              isExpanded.peek()
            ) {
              setIsExpanded(false);
            }
          });

          onCleanup(() => {
            app.disconnect(windowListener);
          });
        }}
      >
        <box
          orientation={Gtk.Orientation.VERTICAL}
          cssClasses={["power-profiles-menu"]}
          spacing={4}
        >
          {profilesList.map((profile) => (
            <button
              cssClasses={activeProfile.as(
                (active) =>
                  active === profile.profile
                    ? ["profile-item", "active"]
                    : ["profile-item"]
              )}
              onClicked={() => {
                powerProfiles.set_active_profile(profile.profile);
                setIsExpanded(false);
              }}
            >
              <box spacing={8} halign={Gtk.Align.START}>
                {/* Profile Icon */}
                <Icon
                  icon={getProfileIcon(profile.profile)}
                  size={20}
                />
                
                {/* Profile Name */}
                <label
                  label={formatProfileName(profile.profile)}
                  halign={Gtk.Align.START}
                  hexpand
                />
                
                {/* Checkmark for active profile */}
                <image
                  iconName="object-select-symbolic"
                  pixelSize={16}
                  visible={activeProfile.as(
                    (active) => active === profile.profile
                  )}
                  cssClasses={["checkmark"]}
                />
              </box>
            </button>
          ))}
        </box>
      </revealer>
    </box>
  );
}