import Network from "gi://AstalNetwork";

export interface NetworkInfo {
  ssid: string;
  strength: number;
  secured: boolean;
  isActive: boolean;
  isSaved: boolean;
  iconName: string;
  accessPoint?: Network.AccessPoint;
}