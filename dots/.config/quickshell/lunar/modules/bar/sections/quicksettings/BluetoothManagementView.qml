pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

import "../../../../components"
import "../../../../components/nav"
import "../../../../core/state"
import "../../../../theme"

Item {
    id: root

    signal backClicked()

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: BluetoothState.deviceVersion++
    }

    width: parent ? parent.width : 318
    height: parent ? parent.height : 380

    function getDeviceIcon(name, defaultIcon) {
        if (!name) return defaultIcon || "bluetooth"
        const lower = name.toLowerCase()
        if (lower.includes("bud") || lower.includes("head") || lower.includes("ear") || lower.includes("airpod") || lower.includes("spacebuds"))
            return "headphones"
        if (lower.includes("phone"))
            return "smartphone"
        if (lower.includes("key") || lower.includes("board"))
            return "keyboard"
        if (lower.includes("mouse"))
            return "mouse"
        if (lower.includes("speaker"))
            return "speaker"
        return defaultIcon || "bluetooth"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ─── Header: Back Button + Title + Scan Button + Toggle Switch ───
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            spacing: 8

            // Back Button
            Rectangle {
                id: backBtn
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                radius: 10
                color: backMouse.containsMouse
                    ? Qt.alpha(Theme.secondaryContainer, 0.88)
                    : Qt.alpha(Theme.surfaceContainerHighest, 0.65)
                scale: backMouse.pressed ? 0.92 : (backMouse.containsMouse ? 1.05 : 1.0)

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                ShellIcon {
                    anchors.centerIn: parent
                    iconName: "arrow_back"
                    implicitSize: 17
                    iconColor: backMouse.containsMouse
                        ? Theme.secondaryContainerForeground
                        : Theme.backgroundForeground
                }

                MouseArea {
                    id: backMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.backClicked()
                }
            }

            // Title
            Text {
                text: "Bluetooth"
                color: Theme.backgroundForeground
                font.pixelSize: 15
                font.weight: Font.DemiBold
                renderType: Text.NativeRendering
                Layout.alignment: Qt.AlignVCenter
            }

            Item { Layout.fillWidth: true }

            // Scan / Discovery Button
            Rectangle {
                id: scanBtn
                visible: BluetoothState.enabled
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 9
                color: scanMouse.containsMouse
                    ? Qt.alpha(Theme.secondaryContainer, 0.88)
                    : Qt.alpha(Theme.surfaceContainerHighest, 0.52)
                scale: scanMouse.pressed ? 0.92 : (scanMouse.containsMouse ? 1.05 : 1.0)

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                ShellIcon {
                    id: scanIcon
                    anchors.centerIn: parent
                    iconName: "refresh"
                    implicitSize: 16
                    iconColor: scanMouse.containsMouse
                        ? Theme.secondaryContainerForeground
                        : Theme.backgroundForeground
                    rotation: BluetoothState.discovering ? 360 : 0

                    Behavior on rotation {
                        NumberAnimation {
                            duration: 800
                            loops: BluetoothState.discovering ? Animation.Infinite : 1
                            from: 0
                            to: 360
                            easing.type: Easing.Linear
                        }
                    }
                }

                MouseArea {
                    id: scanMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: BluetoothState.toggleDiscovering()
                }
            }

            // Bluetooth On/Off Toggle Switch Pill
            Rectangle {
                id: togglePill
                Layout.preferredWidth: 42
                Layout.preferredHeight: 24
                radius: 12
                color: BluetoothState.enabled
                    ? Theme.primary
                    : Qt.alpha(Theme.surfaceContainerHighest, 0.72)

                Behavior on color { ColorAnimation { duration: 200 } }

                Rectangle {
                    id: toggleKnob
                    width: 18
                    height: 18
                    radius: 9
                    anchors.verticalCenter: parent.verticalCenter
                    x: BluetoothState.enabled ? (parent.width - width - 3) : 3
                    color: BluetoothState.enabled
                        ? Theme.primaryForeground
                        : Qt.alpha(Theme.surfaceForeground, 0.75)

                    Behavior on x {
                        NumberAnimation {
                            duration: 220
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.15
                        }
                    }
                    Behavior on color { ColorAnimation { duration: 180 } }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: BluetoothState.toggle()
                }
            }
        }

        // ─── Body: Bluetooth Disabled State ───
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !BluetoothState.enabled

            Column {
                anchors.centerIn: parent
                spacing: 12

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 56
                    height: 56
                    radius: 28
                    color: Qt.alpha(Theme.surfaceContainerHigh, 0.7)

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: "bluetooth_disabled"
                        implicitSize: 28
                        iconColor: Qt.alpha(Theme.surfaceForeground, 0.5)
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Bluetooth is turned off"
                    color: Qt.alpha(Theme.backgroundForeground, 0.7)
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    renderType: Text.NativeRendering
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: turnOnRow.implicitWidth + 24
                    height: 32
                    radius: 16
                    color: turnOnMouse.containsMouse
                        ? Qt.lighter(Theme.primary, 1.1)
                        : Theme.primary
                    scale: turnOnMouse.pressed ? 0.94 : (turnOnMouse.containsMouse ? 1.03 : 1.0)

                    Behavior on scale { NumberAnimation { duration: 120 } }
                    Behavior on color { ColorAnimation { duration: 140 } }

                    Row {
                        id: turnOnRow
                        anchors.centerIn: parent
                        spacing: 6

                        ShellIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "bluetooth"
                            implicitSize: 15
                            iconColor: Theme.primaryForeground
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Turn On"
                            color: Theme.primaryForeground
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            renderType: Text.NativeRendering
                        }
                    }

                    MouseArea {
                        id: turnOnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: BluetoothState.setEnabled(true)
                    }
                }
            }
        }

        // ─── Body: Bluetooth Enabled (Device Lists) ───
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: BluetoothState.enabled

            Flickable {
                id: devicesFlick
                anchors.fill: parent
                contentWidth: width
                contentHeight: devicesContentCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: devicesContentCol
                    width: parent.width
                    spacing: 10

                    // 1. Connected Devices Section
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        visible: BluetoothState.connectedDevices.length > 0

                        Text {
                            text: "Connected"
                            color: Qt.alpha(Theme.backgroundForeground, 0.65)
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            renderType: Text.NativeRendering
                        }

                        Repeater {
                            model: BluetoothState.connectedDevices

                            delegate: Rectangle {
                                id: connCard
                                required property var modelData
                                required property int index

                                readonly property string dName: connCard.modelData.name || connCard.modelData.deviceName || connCard.modelData.address || "Device"
                                readonly property bool hasBattery: connCard.modelData.batteryAvailable ?? false
                                readonly property real batteryPct: Math.round((connCard.modelData.battery ?? 0) * 100)

                                Layout.fillWidth: true
                                Layout.preferredHeight: 52
                                radius: 13
                                color: Qt.alpha(Theme.primaryContainer, 0.72)
                                border.width: 1
                                border.color: Qt.alpha(Theme.primary, 0.35)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 10

                                    Rectangle {
                                        Layout.preferredWidth: 32
                                        Layout.preferredHeight: 32
                                        radius: 9
                                        color: Qt.alpha("#77cf9a", 0.20)

                                        ShellIcon {
                                            anchors.centerIn: parent
                                            iconName: root.getDeviceIcon(connCard.dName, "bluetooth_connected")
                                            implicitSize: 17
                                            iconColor: "#77cf9a"
                                            fill: 1.0
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1

                                        Text {
                                            text: connCard.dName
                                            color: Theme.primaryContainerForeground
                                            font.pixelSize: 12
                                            font.weight: Font.Bold
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                            renderType: Text.NativeRendering
                                        }

                                        RowLayout {
                                            spacing: 4

                                            Text {
                                                text: "Connected"
                                                color: Qt.alpha(Theme.primaryContainerForeground, 0.75)
                                                font.pixelSize: 10
                                                font.weight: Font.Medium
                                                renderType: Text.NativeRendering
                                            }

                                            // Battery Badge if supported
                                            Rectangle {
                                                visible: connCard.hasBattery
                                                Layout.preferredHeight: 14
                                                Layout.preferredWidth: battRow.implicitWidth + 8
                                                radius: 4
                                                color: Qt.alpha(Theme.primary, 0.22)

                                                Row {
                                                    id: battRow
                                                    anchors.centerIn: parent
                                                    spacing: 3

                                                    ShellIcon {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        iconName: connCard.batteryPct > 50 ? "battery_full" : (connCard.batteryPct > 20 ? "battery_5_bar" : "battery_alert")
                                                        implicitSize: 10
                                                        iconColor: Theme.primary
                                                    }

                                                    Text {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: `${connCard.batteryPct}%`
                                                        color: Theme.primary
                                                        font.pixelSize: 9
                                                        font.weight: Font.Bold
                                                        renderType: Text.NativeRendering
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // Disconnect Button
                                    Rectangle {
                                        Layout.preferredHeight: 26
                                        Layout.preferredWidth: disTxt.implicitWidth + 14
                                        topLeftRadius: 9
                                        bottomLeftRadius: 9
                                        topRightRadius: 4
                                        bottomRightRadius: 4
                                        color: disMouse.containsMouse
                                            ? Qt.alpha(Theme.errorContainer, 0.88)
                                            : Qt.alpha(Theme.errorContainer, 0.52)
                                        scale: disMouse.pressed ? 0.94 : (disMouse.containsMouse ? 1.03 : 1.0)

                                        Behavior on color { ColorAnimation { duration: 150 } }

                                        Text {
                                            id: disTxt
                                            anchors.centerIn: parent
                                            text: "Disconnect"
                                            color: Theme.errorContainerForeground
                                            font.pixelSize: 10
                                            font.weight: Font.DemiBold
                                            renderType: Text.NativeRendering
                                        }

                                        MouseArea {
                                            id: disMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: BluetoothState.disconnectDevice(connCard.modelData)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // 2. Paired Devices Section
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        visible: BluetoothState.pairedDevices.length > 0

                        Text {
                            text: "Paired Devices"
                            color: Qt.alpha(Theme.backgroundForeground, 0.65)
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            renderType: Text.NativeRendering
                        }

                        Repeater {
                            model: BluetoothState.pairedDevices

                            delegate: Rectangle {
                                id: pairedCard
                                required property var modelData
                                required property int index

                                readonly property string dName: pairedCard.modelData.name || pairedCard.modelData.deviceName || pairedCard.modelData.address || "Device"

                                Layout.fillWidth: true
                                Layout.preferredHeight: 42
                                topLeftRadius: 10
                                bottomLeftRadius: 10
                                topRightRadius: 5
                                bottomRightRadius: 5
                                color: pairedMouse.containsMouse
                                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.78)
                                    : Qt.alpha(Theme.surfaceContainerHigh, 0.50)

                                Behavior on color { ColorAnimation { duration: 140 } }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 8
                                    spacing: 8

                                    ShellIcon {
                                        iconName: root.getDeviceIcon(pairedCard.dName, "bluetooth")
                                        implicitSize: 16
                                        iconColor: Qt.alpha(Theme.surfaceForeground, 0.75)
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: pairedCard.dName
                                        color: Theme.backgroundForeground
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                        renderType: Text.NativeRendering
                                    }

                                    // Forget button
                                    Rectangle {
                                        Layout.preferredWidth: 24
                                        Layout.preferredHeight: 24
                                        radius: 6
                                        color: forgetMouse.containsMouse ? Qt.alpha(Theme.errorContainer, 0.6) : "transparent"

                                        ShellIcon {
                                            anchors.centerIn: parent
                                            iconName: "close"
                                            implicitSize: 13
                                            iconColor: forgetMouse.containsMouse ? Theme.error : Qt.alpha(Theme.surfaceForeground, 0.5)
                                        }

                                        MouseArea {
                                            id: forgetMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: BluetoothState.forgetDevice(pairedCard.modelData)
                                        }
                                    }

                                    // Connect Button
                                    Rectangle {
                                        Layout.preferredHeight: 24
                                        Layout.preferredWidth: connTxt.implicitWidth + 14
                                        topLeftRadius: 7
                                        bottomLeftRadius: 7
                                        topRightRadius: 4
                                        bottomRightRadius: 4
                                        color: connMouse.containsMouse
                                            ? Qt.lighter(Theme.primary, 1.1)
                                            : Theme.primary
                                        scale: connMouse.pressed ? 0.94 : 1.0

                                        Text {
                                            id: connTxt
                                            anchors.centerIn: parent
                                            text: "Connect"
                                            color: Theme.primaryForeground
                                            font.pixelSize: 10
                                            font.weight: Font.DemiBold
                                            renderType: Text.NativeRendering
                                        }

                                        MouseArea {
                                            id: connMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: BluetoothState.connectDevice(pairedCard.modelData)
                                        }
                                    }
                                }

                                MouseArea {
                                    id: pairedMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    z: -1
                                    onClicked: BluetoothState.connectDevice(pairedCard.modelData)
                                }
                            }
                        }
                    }

                    // 3. Available / Discovered Devices Section
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Text {
                                text: "Available Devices"
                                color: Qt.alpha(Theme.backgroundForeground, 0.65)
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                renderType: Text.NativeRendering
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                visible: BluetoothState.discovering
                                text: "Scanning…"
                                color: Theme.primary
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                renderType: Text.NativeRendering
                            }
                        }

                        Repeater {
                            model: BluetoothState.availableDevices

                            delegate: Rectangle {
                                id: availCard
                                required property var modelData
                                required property int index

                                readonly property string dName: availCard.modelData.name || availCard.modelData.deviceName || availCard.modelData.address || "Unknown"

                                Layout.fillWidth: true
                                Layout.preferredHeight: 40
                                topLeftRadius: 10
                                bottomLeftRadius: 10
                                topRightRadius: 5
                                bottomRightRadius: 5
                                color: availMouse.containsMouse
                                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.78)
                                    : Qt.alpha(Theme.surfaceContainerHigh, 0.45)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 8
                                    spacing: 8

                                    ShellIcon {
                                        iconName: root.getDeviceIcon(availCard.dName, "bluetooth")
                                        implicitSize: 15
                                        iconColor: Qt.alpha(Theme.surfaceForeground, 0.65)
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: availCard.dName
                                        color: Theme.backgroundForeground
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                        renderType: Text.NativeRendering
                                    }

                                    // Pair Button
                                    Rectangle {
                                        Layout.preferredHeight: 24
                                        Layout.preferredWidth: pairTxt.implicitWidth + 14
                                        topLeftRadius: 7
                                        bottomLeftRadius: 7
                                        topRightRadius: 4
                                        bottomRightRadius: 4
                                        color: pairMouse.containsMouse
                                            ? Qt.alpha(Theme.primary, 0.9)
                                            : Qt.alpha(Theme.primaryContainer, 0.8)

                                        Text {
                                            id: pairTxt
                                            anchors.centerIn: parent
                                            text: "Pair"
                                            color: pairMouse.containsMouse ? Theme.primaryForeground : Theme.primaryContainerForeground
                                            font.pixelSize: 10
                                            font.weight: Font.DemiBold
                                            renderType: Text.NativeRendering
                                        }

                                        MouseArea {
                                            id: pairMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: BluetoothState.pairDevice(availCard.modelData)
                                        }
                                    }
                                }

                                MouseArea {
                                    id: availMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    z: -1
                                    onClicked: BluetoothState.pairDevice(availCard.modelData)
                                }
                            }
                        }

                        // Empty State for Available Devices
                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 50
                            visible: BluetoothState.availableDevices.length === 0

                            Text {
                                anchors.centerIn: parent
                                text: BluetoothState.discovering ? "Searching for devices…" : "No devices found (tap refresh to scan)"
                                color: Qt.alpha(Theme.backgroundForeground, 0.5)
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                renderType: Text.NativeRendering
                            }
                        }
                    }
                }
            }
        }
    }
}
