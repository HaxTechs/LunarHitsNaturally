import app from "ags/gtk4/app";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/bar";
const menu_svg = `${ICON_PATH}/menu.svg`;

export function SystemMenuButton() {
  return (
    <button
      cssClasses={["system-menu-button", "bar-button"]}
      onClicked={() => {
        console.log("🔘 System menu button clicked!");
        const win = app.get_window("system-menu");
        console.log("📦 Window object:", win);
        
        if (win) {
          const currentVisible = win.get_visible();
          console.log("👁️  Current visibility:", currentVisible);
          console.log("🔄 Setting visibility to:", !currentVisible);
          win.set_visible(!currentVisible);
        } else {
          console.error("❌ System menu window not found!");
          console.log("📋 Available windows:", app.get_windows().map(w => w.name));
        }
      }}
      tooltipText="Quick Settings"
    >
      <Icon icon={menu_svg} size={18} cssClasses={["menu-icon"]} />
    </button>
  );
}