import { createBinding, createComputed } from "ags";
import { Gtk } from "ags/gtk4";
import Battery from "gi://AstalBattery";

const PILL_WIDTH = 50;

export function BatteryModule() {
  const battery = Battery.get_default();

  const percent = createBinding(battery, "percentage").as((p) =>
    Math.max(0, Math.min(100, Math.round(p * 100))),
  );

  const fillWidth = createBinding(battery, "percentage").as((p) => {
    const clamped = Math.max(0, Math.min(1, p));
    if (clamped <= 0) return 0;
    return Math.max(8, Math.round(clamped * PILL_WIDTH));
  });

  const fillClasses = createComputed(() => {
    const p = battery.percentage;
    const charging = battery.charging;

    if (charging) return ["bar-battery-fill", "charging"];
    if (p <= 0.1) return ["bar-battery-fill", "critical"];
    if (p <= 0.2) return ["bar-battery-fill", "low"];
    if (p <= 0.45) return ["bar-battery-fill", "mid"];
    if (p >= 0.95) return ["bar-battery-fill", "full"];
    return ["bar-battery-fill", "high"];
  });

  const tooltipText = createComputed(() => {
    const current = percent();
    if (battery.charging) return `Battery ${current}% (charging)`;
    return `Battery ${current}%`;
  });

  return (
    <box
      cssClasses={["bar-battery-module"]}
      visible={createBinding(battery, "isPresent")}
      tooltipText={tooltipText}
    >
      <overlay
        cssClasses={["bar-battery-pill"]}
        widthRequest={PILL_WIDTH}
        heightRequest={22}
        overflow={Gtk.Overflow.HIDDEN}
      >
        <box cssClasses={["bar-battery-track"]} />
        <box
          $type="overlay"
          cssClasses={fillClasses}
          halign={Gtk.Align.START}
          widthRequest={fillWidth}
        />
        <label
          $type="overlay"
          cssClasses={["bar-battery-value"]}
          label={percent.as((p) => `${p}`)}
          halign={Gtk.Align.CENTER}
          valign={Gtk.Align.CENTER}
        />
      </overlay>
    </box>
  );
}
