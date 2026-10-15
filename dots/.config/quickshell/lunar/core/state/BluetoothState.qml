pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

// End-4's BluetoothStatus pattern, adapted to Lunar's native BlueZ service.
Singleton {
    id: root

    readonly property bool available: Bluetooth.adapters.values.length > 0
    readonly property bool enabled: root.adapter?.enabled ?? false
    property int deviceVersion: 0

    Connections {
        target: Bluetooth.adapters
        function onValuesChanged() { root.deviceVersion++ }
        function onRowsInserted() { root.deviceVersion++ }
    }

    Connections {
        target: Bluetooth.devices
        function onValuesChanged() { root.deviceVersion++ }
        function onRowsInserted() { root.deviceVersion++ }
        function onRowsRemoved() { root.deviceVersion++ }
        function onDataChanged() { root.deviceVersion++ }
    }

    readonly property var adapter: {
        const _v = root.deviceVersion
        return Bluetooth.defaultAdapter
    }
    readonly property bool discovering: root.adapter?.discovering ?? false

    readonly property var allDevices: {
        const _v = root.deviceVersion
        return Bluetooth.devices?.values || []
    }
    readonly property var connectedDevices: allDevices.filter(device => device.connected)
    readonly property var firstConnectedDevice: connectedDevices.length > 0 ? connectedDevices[0] : null
    readonly property int connectedDeviceCount: connectedDevices.length
    readonly property bool connected: connectedDeviceCount > 0
    readonly property string deviceName: firstConnectedDevice?.name || firstConnectedDevice?.deviceName || (root.enabled ? "Not connected" : "Bluetooth off")

    readonly property var pairedDevices: allDevices.filter(device => device.paired && !device.connected)
    readonly property var availableDevices: allDevices.filter(device => !device.paired && !device.connected && (device.name?.length > 0 || device.deviceName?.length > 0))

    function toggle() {
        if (root.adapter)
            root.adapter.enabled = !root.adapter.enabled
    }

    function setEnabled(enabled) {
        if (root.adapter)
            root.adapter.enabled = enabled
    }

    function setDiscovering(discovering) {
        if (root.adapter)
            root.adapter.discovering = discovering
    }

    function toggleDiscovering() {
        if (root.adapter)
            root.adapter.discovering = !root.adapter.discovering
    }

    function connectDevice(device) {
        if (!device) return
        if (typeof device.connect === "function") {
            device.connect()
        } else if (device.address) {
            Quickshell.execDetached(["bluetoothctl", "connect", device.address])
        }
    }

    function disconnectDevice(device) {
        if (!device) return
        if (typeof device.disconnect === "function") {
            device.disconnect()
        } else if (device.address) {
            Quickshell.execDetached(["bluetoothctl", "disconnect", device.address])
        }
    }

    function pairDevice(device) {
        if (!device) return
        if (typeof device.pair === "function") {
            device.pair()
        } else if (device.address) {
            Quickshell.execDetached(["bluetoothctl", "pair", device.address])
        }
    }

    function forgetDevice(device) {
        if (!device) return
        if (typeof device.forget === "function") {
            device.forget()
        } else if (device.address) {
            Quickshell.execDetached(["bluetoothctl", "remove", device.address])
        }
    }
}
