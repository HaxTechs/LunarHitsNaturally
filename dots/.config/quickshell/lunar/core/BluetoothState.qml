pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

// End-4's BluetoothStatus pattern, adapted to Lunar's native BlueZ service.
Singleton {
    id: root

    readonly property bool available: Bluetooth.adapters.values.length > 0
    readonly property bool enabled: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property var connectedDevices: Bluetooth.devices.values.filter(device => device.connected)
    readonly property var firstConnectedDevice: connectedDevices.length > 0 ? connectedDevices[0] : null
    readonly property int connectedDeviceCount: connectedDevices.length
    readonly property bool connected: connectedDeviceCount > 0
    readonly property string deviceName: firstConnectedDevice?.name || (enabled ? "Not connected" : "Bluetooth off")
    readonly property var pairedDevices: Bluetooth.devices.values.filter(device => device.paired && !device.connected)

    function toggle() {
        if (Bluetooth.defaultAdapter)
            Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled
    }

    function setEnabled(enabled) {
        if (Bluetooth.defaultAdapter)
            Bluetooth.defaultAdapter.enabled = enabled
    }
}
