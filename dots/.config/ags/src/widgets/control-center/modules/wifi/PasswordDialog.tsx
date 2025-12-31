import { Gtk } from "ags/gtk4";
import { Icon } from "../../../../global/components/Icon";
import {
  selectedNetwork,
  setShowPasswordDialog,
  passwordInput,
  setPasswordInput,
  errorMessage,
  setErrorMessage,
  isConnecting,
  scanTimer,
  setScanTimer,
  connectToNetwork,
} from "../../../../utils/wifi";

const ICON_PATH = "src/global/assets/svg/wifi";
const lock_svg = `${ICON_PATH}/lock.svg`;

export function PasswordDialog() {
  const handleCancel = () => {
    setShowPasswordDialog(false);
    setErrorMessage("");
  };

  const handleConnect = () => {
    const network = selectedNetwork.peek();
    const password = passwordInput.peek();
    if (network && password) {
      connectToNetwork(network.ssid, password);
    }
  };

  return (
    <box
      orientation={Gtk.Orientation.VERTICAL}
      cssClasses={["password-dialog"]}
      spacing={8}
    >
      {/* Network Name */}
      <label
        label={selectedNetwork.as((sn) => sn ? sn.ssid : "")}
        cssClasses={["password-dialog-title"]}
        halign={Gtk.Align.START}
      />
      
      {/* Password Input */}
      <box cssClasses={["password-input-box"]}>
        <Icon icon={lock_svg} size={18} cssClasses={["password-icon"]} />
        <entry
          placeholderText="Enter Password..."
          visibility={false}
          text={passwordInput}
          cssClasses={["password-entry"]}
          onNotifyText={(self) => {
            setPasswordInput(self.text);
            scanTimer.peek()?.cancel();
            setScanTimer(null);
          }}
          onActivate={handleConnect}
          hexpand
        />
      </box>
      
      {/* Error Message */}
      <box visible={errorMessage.as((e) => e !== "")}>
        <label 
          label={errorMessage} 
          hexpand 
          cssClasses={["error-message"]}
          halign={Gtk.Align.START}
        />
      </box>
      
      {/* Action Buttons */}
      <box spacing={8}>
        <button
          label={isConnecting.as((c) => c ? "Connecting..." : "Connect")}
          cssClasses={["connect-button", "primary-button"]}
          sensitive={isConnecting.as((c) => !c)}
          onClicked={handleConnect}
          hexpand
        />
        <button
          label="Cancel"
          cssClasses={["cancel-button", "secondary-button"]}
          onClicked={handleCancel}
        />
      </box>
    </box>
  );
}