import { createState } from "ags";

const [selectedAppFilter, setSelectedAppFilterState] = createState<string | null>(
  null,
);

export { selectedAppFilter };

export function setNotificationPanelAppFilter(appName: string | null) {
  setSelectedAppFilterState(appName);
}

export function clearNotificationPanelAppFilter() {
  setSelectedAppFilterState(null);
}
