pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

// Reactive NetworkManager wrapper. It exposes the same state a future network
// picker needs without polling or parsing nmcli output.
Singleton {
    id: root

    readonly property bool available: Networking.backend !== NetworkBackendType.None
    property int networkVersion: 0

    Connections {
        target: Networking.devices
        function onValuesChanged() { root.networkVersion++ }
        function onRowsInserted() { root.networkVersion++ }
        function onRowsRemoved() { root.networkVersion++ }
    }

    Connections {
        target: root.wifiDevice ? root.wifiDevice.networks : null
        function onValuesChanged() { root.networkVersion++ }
        function onRowsInserted() { root.networkVersion++ }
        function onRowsRemoved() { root.networkVersion++ }
        function onDataChanged() { root.networkVersion++ }
    }

    readonly property var wifiDevice: {
        const _v = root.networkVersion
        const devs = Networking.devices?.values || []
        for (let i = 0; i < devs.length; i++) {
            if (devs[i].type === DeviceType.Wifi) return devs[i]
        }
        return null
    }
    readonly property bool wifiAvailable: wifiDevice !== null
    readonly property bool wifiEnabled: Networking.wifiEnabled

    readonly property var rawWifiNetworks: {
        const _v = root.networkVersion
        return wifiDevice?.networks?.values ?? []
    }

    // Deduplicated and sorted networks: connected first, then known/saved, then highest signal, filtering out empty SSIDs
    readonly property var wifiNetworks: {
        const raw = root.rawWifiNetworks
        if (!raw || raw.length === 0) return []
        const map = new Map()
        for (let i = 0; i < raw.length; i++) {
            const net = raw[i]
            const name = net.name ? net.name.trim() : ""
            if (!name) continue
            if (!map.has(name) || net.connected || (net.signalStrength > map.get(name).signalStrength && !map.get(name).connected)) {
                map.set(name, net)
            }
        }
        const list = Array.from(map.values())
        list.sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            if (a.known !== b.known) return a.known ? -1 : 1
            return (b.signalStrength || 0) - (a.signalStrength || 0)
        })
        return list
    }

    readonly property var connectedWifi: rawWifiNetworks.find(network => network.connected) ?? null
    readonly property bool connected: connectedWifi !== null
    readonly property string networkName: connectedWifi?.name || (wifiEnabled ? "No network" : "Wi-Fi off")
    readonly property real signalStrength: connectedWifi?.signalStrength ?? 0

    property bool isScanning: false

    function setWifiEnabled(enabled) {
        if (root.available)
            Networking.wifiEnabled = enabled
    }

    function toggleWifi() {
        root.setWifiEnabled(!root.wifiEnabled)
    }

    function rescan() {
        root.isScanning = true
        if (root.wifiDevice)
            root.wifiDevice.scannerEnabled = true
        Quickshell.execDetached(["nmcli", "dev", "wifi", "rescan"])
        scanTimer.restart()
    }

    Timer {
        id: scanTimer
        interval: 3500
        repeat: false
        onTriggered: root.isScanning = false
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

    function forget(network) {
        if (network && typeof network.forget === "function")
            network.forget()
    }
}
