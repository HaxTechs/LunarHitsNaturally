pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking

import "../../../../components"
import "../../../../components/nav"
import "../../../../core/state"
import "../../../../theme"

Item {
    id: root

    signal backClicked()

    property var selectedNetworkForAuth: null
    property string passwordInput: ""
    property bool showPassword: false
    property bool isConnecting: false

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: NetworkState.networkVersion++
    }

    width: parent ? parent.width : 318
    height: parent ? parent.height : 380

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ─── Header: Back Button + Title + Rescan Button + Toggle Switch ───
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
                text: "Wi-Fi"
                color: Theme.backgroundForeground
                font.pixelSize: 15
                font.weight: Font.DemiBold
                renderType: Text.NativeRendering
                Layout.alignment: Qt.AlignVCenter
            }

            Item { Layout.fillWidth: true }

            // Rescan Button
            Rectangle {
                id: rescanBtn
                visible: NetworkState.wifiEnabled
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 9
                color: rescanMouse.containsMouse
                    ? Qt.alpha(Theme.secondaryContainer, 0.88)
                    : Qt.alpha(Theme.surfaceContainerHighest, 0.52)
                scale: rescanMouse.pressed ? 0.92 : (rescanMouse.containsMouse ? 1.05 : 1.0)

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                ShellIcon {
                    id: rescanIcon
                    anchors.centerIn: parent
                    iconName: "refresh"
                    implicitSize: 16
                    iconColor: rescanMouse.containsMouse
                        ? Theme.secondaryContainerForeground
                        : Theme.backgroundForeground
                    rotation: NetworkState.isScanning ? 360 : 0

                    Behavior on rotation {
                        NumberAnimation {
                            duration: 800
                            loops: NetworkState.isScanning ? Animation.Infinite : 1
                            from: 0
                            to: 360
                            easing.type: Easing.Linear
                        }
                    }
                }

                MouseArea {
                    id: rescanMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: NetworkState.rescan()
                }
            }

            // Wi-Fi On/Off Toggle Switch Pill
            Rectangle {
                id: togglePill
                Layout.preferredWidth: 42
                Layout.preferredHeight: 24
                radius: 12
                color: NetworkState.wifiEnabled
                    ? Theme.primary
                    : Qt.alpha(Theme.surfaceContainerHighest, 0.72)

                Behavior on color { ColorAnimation { duration: 200 } }

                Rectangle {
                    id: toggleKnob
                    width: 18
                    height: 18
                    radius: 9
                    anchors.verticalCenter: parent.verticalCenter
                    x: NetworkState.wifiEnabled ? (parent.width - width - 3) : 3
                    color: NetworkState.wifiEnabled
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
                    onClicked: NetworkState.toggleWifi()
                }
            }
        }

        // ─── Body: Wi-Fi Disabled State ───
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !NetworkState.wifiEnabled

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
                        iconName: "wifi_off"
                        implicitSize: 28
                        iconColor: Qt.alpha(Theme.surfaceForeground, 0.5)
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Wi-Fi is turned off"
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
                            iconName: "wifi"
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
                        onClicked: NetworkState.setWifiEnabled(true)
                    }
                }
            }
        }

        // ─── Body: Wi-Fi Enabled (Networks List) ───
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: NetworkState.wifiEnabled

            Flickable {
                id: networksFlick
                anchors.fill: parent
                contentWidth: width
                contentHeight: networksContentCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: networksContentCol
                    width: parent.width
                    spacing: 8

                    // 1. Prominent Connected Network Card (if connected)
                    Rectangle {
                        id: connectedCard
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        visible: NetworkState.connected && NetworkState.connectedWifi !== null
                        radius: 14
                        color: Qt.alpha(Theme.primaryContainer, 0.75)
                        border.width: 1
                        border.color: Qt.alpha(Theme.primary, 0.35)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            // Green-tinted WiFi Signal Icon Badge
                            Rectangle {
                                Layout.preferredWidth: 34
                                Layout.preferredHeight: 34
                                radius: 10
                                color: Qt.alpha("#77cf9a", 0.20)

                                ShellIcon {
                                    anchors.centerIn: parent
                                    iconName: "wifi"
                                    implicitSize: 18
                                    iconColor: "#77cf9a"
                                    fill: 1.0
                                }
                            }

                            // Network SSID and status
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: NetworkState.networkName
                                    color: Theme.primaryContainerForeground
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                    renderType: Text.NativeRendering
                                }

                                Text {
                                    text: "Connected"
                                    color: Qt.alpha(Theme.primaryContainerForeground, 0.78)
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                    renderType: Text.NativeRendering
                                }
                            }

                            // Disconnect Button (Asymmetric Inner Corners)
                            Rectangle {
                                id: disconnectBtn
                                Layout.preferredHeight: 26
                                Layout.preferredWidth: disconnectText.implicitWidth + 16
                                topLeftRadius: 10
                                bottomLeftRadius: 10
                                topRightRadius: 4
                                bottomRightRadius: 4
                                color: disconnectMouse.containsMouse
                                    ? Qt.alpha(Theme.errorContainer, 0.88)
                                    : Qt.alpha(Theme.errorContainer, 0.52)
                                scale: disconnectMouse.pressed ? 0.94 : (disconnectMouse.containsMouse ? 1.03 : 1.0)

                                Behavior on color { ColorAnimation { duration: 150 } }
                                Behavior on scale { NumberAnimation { duration: 120 } }

                                Text {
                                    id: disconnectText
                                    anchors.centerIn: parent
                                    text: "Disconnect"
                                    color: Theme.errorContainerForeground
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                    renderType: Text.NativeRendering
                                }

                                MouseArea {
                                    id: disconnectMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: NetworkState.disconnect()
                                }
                            }
                        }
                    }

                    // Section Title: Available Networks
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 2
                        spacing: 6

                        Text {
                            text: "Available Networks"
                            color: Qt.alpha(Theme.backgroundForeground, 0.65)
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            renderType: Text.NativeRendering
                        }

                        Item { Layout.fillWidth: true }

                        // Scanning Indicator
                        Text {
                            visible: NetworkState.isScanning
                            text: "Scanning…"
                            color: Theme.primary
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                            renderType: Text.NativeRendering
                        }
                    }

                    // Available Networks List Repeater
                    Repeater {
                        model: NetworkState.wifiNetworks.filter(net => !net.connected)

                        delegate: Rectangle {
                            id: netCard
                            required property var modelData
                            required property int index

                            readonly property bool isSelectedForAuth: root.selectedNetworkForAuth === netCard.modelData
                            readonly property bool isKnown: netCard.modelData.known ?? false
                            readonly property bool isOpenSec: (netCard.modelData.security === WifiSecurityType.Open) || (netCard.modelData.security === 0)
                            readonly property real strength: netCard.modelData.signalStrength || 0

                            Layout.fillWidth: true
                            Layout.preferredHeight: isSelectedForAuth ? (cardCol.implicitHeight + 12) : 40

                            onIsSelectedForAuthChanged: {
                                if (isSelectedForAuth) {
                                    pwdInput.forceActiveFocus()
                                }
                            }

                            Behavior on Layout.preferredHeight {
                                NumberAnimation { duration: 200; easing.type: Easing.OutBack; easing.overshoot: 1.06 }
                            }

                            // Asymmetric inner corners
                            topLeftRadius: 11
                            bottomLeftRadius: 11
                            topRightRadius: 5
                            bottomRightRadius: 5
                            color: isSelectedForAuth
                                ? Qt.alpha(Theme.surfaceContainerHighest, 0.90)
                                : (netMouse.containsMouse
                                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.75)
                                    : Qt.alpha(Theme.surfaceContainerHigh, 0.50))
                            border.width: isSelectedForAuth ? 1 : 0
                            border.color: Theme.primary
                            clip: true

                            Behavior on color { ColorAnimation { duration: 140 } }

                            ColumnLayout {
                                id: cardCol
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 6

                                // Network Item Header Row
                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 28
                                    spacing: 8

                                    // Signal Icon
                                    ShellIcon {
                                        iconName: netCard.strength > 0.65
                                            ? "wifi"
                                            : (netCard.strength > 0.35 ? "wifi_1_bar" : "wifi")
                                        implicitSize: 15
                                        iconColor: netCard.strength > 0.5
                                            ? Theme.primary
                                            : Qt.alpha(Theme.surfaceForeground, 0.7)
                                    }

                                    // SSID Name
                                    Text {
                                        Layout.fillWidth: true
                                        text: netCard.modelData.name || "Hidden Network"
                                        color: Theme.backgroundForeground
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                        renderType: Text.NativeRendering
                                    }

                                    // Saved badge
                                    Rectangle {
                                        visible: netCard.isKnown
                                        Layout.preferredHeight: 16
                                        Layout.preferredWidth: savedTxt.implicitWidth + 8
                                        radius: 4
                                        color: Qt.alpha(Theme.primary, 0.16)

                                        Text {
                                            id: savedTxt
                                            anchors.centerIn: parent
                                            text: "Saved"
                                            color: Theme.primary
                                            font.pixelSize: 9
                                            font.weight: Font.Bold
                                            renderType: Text.NativeRendering
                                        }
                                    }

                                    // Security Lock Icon (if not open)
                                    ShellIcon {
                                        visible: !netCard.isOpenSec
                                        iconName: "lock"
                                        implicitSize: 13
                                        iconColor: Qt.alpha(Theme.surfaceForeground, 0.55)
                                    }

                                    // Action / Connect arrow
                                    ShellIcon {
                                        iconName: netCard.isSelectedForAuth ? "expand_less" : "chevron_right"
                                        implicitSize: 14
                                        iconColor: Qt.alpha(Theme.surfaceForeground, 0.6)
                                    }
                                }

                                // Inline Password Input Area (expanded when selected)
                                ColumnLayout {
                                    id: authCol
                                    visible: netCard.isSelectedForAuth
                                    Layout.fillWidth: true
                                    spacing: 8

                                    // Password Entry Field
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 32
                                        radius: 8
                                        color: Qt.alpha(Theme.surfaceContainerLowest, 0.85)
                                        border.width: 1
                                        border.color: pwdInput.activeFocus ? Theme.primary : Qt.alpha(Theme.outlineVariant, 0.4)

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 8
                                            anchors.rightMargin: 6
                                            spacing: 6

                                            TextInput {
                                                id: pwdInput
                                                Layout.fillWidth: true
                                                Layout.alignment: Qt.AlignVCenter
                                                text: root.passwordInput
                                                echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                                                color: Theme.backgroundForeground
                                                font.pixelSize: 11
                                                focus: netCard.isSelectedForAuth
                                                onTextChanged: root.passwordInput = text
                                                onAccepted: {
                                                    if (root.passwordInput.length > 0) {
                                                        NetworkState.connect(netCard.modelData, root.passwordInput)
                                                        root.selectedNetworkForAuth = null
                                                        root.passwordInput = ""
                                                    }
                                                }

                                                Text {
                                                    text: "Enter Wi-Fi password…"
                                                    color: Qt.alpha(Theme.surfaceForeground, 0.45)
                                                    font.pixelSize: 11
                                                    visible: !pwdInput.text && !pwdInput.activeFocus
                                                    anchors.fill: parent
                                                    verticalAlignment: Text.AlignVCenter
                                                    renderType: Text.NativeRendering
                                                }
                                            }

                                            // Show / Hide Password Eye Toggle
                                            Rectangle {
                                                Layout.preferredWidth: 22
                                                Layout.preferredHeight: 22
                                                radius: 4
                                                color: eyeMouse.containsMouse ? Qt.alpha(Theme.surfaceContainerHigh, 0.6) : "transparent"

                                                ShellIcon {
                                                    anchors.centerIn: parent
                                                    iconName: root.showPassword ? "visibility_off" : "visibility"
                                                    implicitSize: 14
                                                    iconColor: Qt.alpha(Theme.surfaceForeground, 0.7)
                                                }

                                                MouseArea {
                                                    id: eyeMouse
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: root.showPassword = !root.showPassword
                                                }
                                            }
                                        }
                                    }

                                    // Connect & Cancel Buttons Row
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 26
                                        spacing: 6

                                        Item { Layout.fillWidth: true }

                                        // Cancel Button
                                        Rectangle {
                                            Layout.preferredHeight: 24
                                            Layout.preferredWidth: cancelTxt.implicitWidth + 14
                                            topLeftRadius: 7
                                            bottomLeftRadius: 7
                                            topRightRadius: 4
                                            bottomRightRadius: 4
                                            color: cancelMouse.containsMouse
                                                ? Qt.alpha(Theme.surfaceContainerHighest, 0.9)
                                                : Qt.alpha(Theme.surfaceContainerHigh, 0.7)

                                            Text {
                                                id: cancelTxt
                                                anchors.centerIn: parent
                                                text: "Cancel"
                                                color: Theme.backgroundForeground
                                                font.pixelSize: 10
                                                font.weight: Font.Medium
                                                renderType: Text.NativeRendering
                                            }

                                            MouseArea {
                                                id: cancelMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    root.selectedNetworkForAuth = null
                                                    root.passwordInput = ""
                                                }
                                            }
                                        }

                                        // Connect Button
                                        Rectangle {
                                            Layout.preferredHeight: 24
                                            Layout.preferredWidth: connectTxt.implicitWidth + 16
                                            topLeftRadius: 4
                                            bottomLeftRadius: 4
                                            topRightRadius: 7
                                            bottomRightRadius: 7
                                            color: connectMouse.containsMouse
                                                ? Qt.lighter(Theme.primary, 1.1)
                                                : Theme.primary
                                            scale: connectMouse.pressed ? 0.94 : 1.0

                                            Text {
                                                id: connectTxt
                                                anchors.centerIn: parent
                                                text: "Connect"
                                                color: Theme.primaryForeground
                                                font.pixelSize: 10
                                                font.weight: Font.DemiBold
                                                renderType: Text.NativeRendering
                                            }

                                            MouseArea {
                                                id: connectMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (root.passwordInput.length > 0) {
                                                        NetworkState.connect(netCard.modelData, root.passwordInput)
                                                        root.selectedNetworkForAuth = null
                                                        root.passwordInput = ""
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // Click Area to select network
                            MouseArea {
                                id: netMouse
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                height: 40
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (netCard.isSelectedForAuth) {
                                        root.selectedNetworkForAuth = null
                                        root.passwordInput = ""
                                    } else if (netCard.isKnown || netCard.isOpenSec) {
                                        NetworkState.connect(netCard.modelData)
                                    } else {
                                        root.selectedNetworkForAuth = netCard.modelData
                                        root.passwordInput = ""
                                        root.showPassword = false
                                    }
                                }
                            }
                        }
                    }

                    // Empty networks state
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 60
                        visible: NetworkState.wifiNetworks.filter(net => !net.connected).length === 0

                        Text {
                            anchors.centerIn: parent
                            text: NetworkState.isScanning ? "Scanning for networks…" : "No other networks found"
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
