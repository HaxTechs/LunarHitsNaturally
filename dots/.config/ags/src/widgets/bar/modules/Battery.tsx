import { createBinding, createComputed } from "ags";
import Battery from "gi://AstalBattery";

export function BatteryModule() {
  const battery = Battery.get_default();

  const tooltipText = createComputed(() => {
    const percent = Math.round(battery.percentage * 100);
    if (battery.charging) return `Battery ${percent}% (charging)`;
    return `Battery ${percent}%`;
  });

  return (
    <box
      cssClasses={["bar-battery-module"]}
      visible={createBinding(battery, "isPresent")}
      spacing={4}
      tooltipText={tooltipText}
    >
      <image
        iconName={createBinding(battery, "batteryIconName")}
        cssClasses={["bar-battery-icon"]}
      />
      <label
        cssClasses={["bar-battery-percent"]}
        label={createBinding(battery, "percentage").as(
          (p) => `${Math.round(p * 100)}%`,
        )}
      />
    </box>
  );
}
