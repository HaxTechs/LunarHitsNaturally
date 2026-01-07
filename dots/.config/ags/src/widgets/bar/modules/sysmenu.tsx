import app from "ags/gtk4/app";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/bar";
const menu_svg = `${ICON_PATH}/menu.svg`;

export function SystemMenuButton() {
  return (
    <button
      cssClasses={["system-menu-button", "bar-button"]}
      onClicked={() => {
        const win = app.get_window("system-menu");
        
        if (win) {
          const currentVisible = win.get_visible();
          win.set_visible(!currentVisible);
        } else {
          console.error(" System menu window not found!");
        }
      }}
      tooltipText="Quick Settings"
    >
      <Icon icon={menu_svg} size={14} cssClasses={["menu-icon"]} />
    </button>
  );
}