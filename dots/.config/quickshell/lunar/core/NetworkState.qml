pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

// Reactive NetworkManager wrapper. It exposes the same state a future network
// picker needs without polling or parsing nmcli output.
Singleton {
    id: root

    readonly property bool available: Networking.backend !== NetworkBackendType.None
    readonly property var wifiDevice: Networking.devices.values.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property bool wifiAvailable: wifiDevice !== null
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property var wifiNetworks: wifiDevice?.networks.values ?? []
    readonly property var connectedWifi: wifiNetworks.find(network => network.connected) ?? null
    readonly property bool connected: connectedWifi !== null
    readonly property string networkName: connectedWifi?.name || (wifiEnabled ? "No network" : "Wi-Fi off")
    readonly property real signalStrength: connectedWifi?.signalStrength ?? 0

    function setWifiEnabled(enabled) {
        if (root.available)
            Networking.wifiEnabled = enabled
    }

    function toggleWifi() {
        root.setWifiEnabled(!root.wifiEnabled)
    }

    function rescan() {
        if (root.wifiDevice)
            root.wifiDevice.scannerEnabled = true
    }

    function connect(network, password) {
        if (!network)
            return

        if (password !== undefined && password !== null && password.length > 0)
            network.connectWithPsk(password)
        else
            network.connect()
    }

    function disconnect() {
        if (root.connectedWifi)
            root.connectedWifi.disconnect()
    }
}
