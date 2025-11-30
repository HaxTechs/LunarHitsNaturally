import GLib from "gi://GLib?version=2.0";
import { initializeConfig, defineOption } from "./utils/config";

const options = initializeConfig(
  `${GLib.get_user_config_dir()}/ags/config.json`,
  {
    "hardware-monitor.notifications.enable": defineOption(true),
    "notification-center.max-notifications": defineOption(4),
  },
);

export default options;