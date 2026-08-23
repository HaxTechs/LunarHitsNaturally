pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import "../../../components"
import "../../../components/nav"
import "../../../core"
import "../../../theme"

DynamicShape {
    id: root

    property bool showMoreControls: false

    readonly property int surfacePaddingX: 7
    readonly property int surfacePaddingY: 3
    readonly property int surfaceRadius: Variables.radiusXl
    readonly property color activeTileColor: Qt.alpha(Theme.primaryContainer, 0.88)
    readonly property color inactiveTileColor: Qt.alpha(Theme.surfaceContainerHighest, 0.82)
    readonly property color connectedTint: "#77cf9a"

    function ellipsize(value, limit) {
        if (!value || value.length <= limit)
            return value || ""
        return value.slice(0, Math.max(0, limit - 1)) + "…"
    }

    horizontalAnchor: "right"
    verticalAnchor: "top"
    anchorY: root.parent ? (root.parent.height - root.collapsedHeight) / 2 : 0

    collapsedWidth: root.collapsedItem ? root.collapsedItem.implicitWidth : 92
    collapsedHeight: root.collapsedItem ? root.collapsedItem.implicitHeight : 26
    collapsedRadius: root.surfaceRadius
    collapsedContentMargins: 0

    expandedWidth: 398
    expandedHeight: root.showMoreControls ? 568 : 414
    expandedRadius: Variables.radiusPanelLarge
    expandedContentMargins: Variables.spaceLg

    shapeColor: Qt.alpha(Theme.surfaceContainerHigh, 0.97)
    dropGap: Variables.spaceDshape
    animationDuration: 460
    openEasing: Easing.OutBack
    bounceOvershoot: 1.16

    onOpened: PopupState.open("quick-settings", root.anchorX, root.expandedHeight + root.dropGap)
    onClosed: {
        root.showMoreControls = false
        if (PopupState.activeShape === "quick-settings")
            PopupState.close()
    }

    Connections {
        target: PopupState

        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "quick-settings")
                root.close()
        }
    }

    component StatusPill: Rectangle {
        id: statusPill

        required property string iconName
        required property string statusText
        required property bool active
        property color accentColor: root.connectedTint

        width: statusRow.implicitWidth + 12
        height: 20
        radius: height / 2
        color: active ? Qt.alpha(accentColor, 0.16) : Qt.alpha(Theme.surfaceVariant, 0.35)

        Row {
            id: statusRow
            anchors.centerIn: parent
            spacing: 4

            ShellIcon {
                anchors.verticalCenter: parent.verticalCenter
                iconName: statusPill.iconName
                iconColor: statusPill.active ? statusPill.accentColor : Theme.surfaceVariantForeground
                implicitSize: 12
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: statusPill.statusText
                color: statusPill.active ? statusPill.accentColor : Theme.surfaceVariantForeground
                font.pixelSize: 10
                font.weight: Font.Medium
                renderType: Text.NativeRendering
            }
        }
    }

    component ExpressiveTile: MouseArea {
        id: tile

        required property string iconName
        property string label: ""
        property string detail: ""
        property bool checked: false
        property bool prominent: false
        property bool wide: false
        property bool muted: false
        signal triggered()

        hoverEnabled: true
        implicitWidth: tile.wide ? 198 : 82
        implicitHeight: tile.wide ? 82 : 82

        onClicked: tile.triggered()

        Rectangle {
            id: tileSurface
            anchors.fill: parent
            radius: tile.prominent || tile.wide ? height / 2 : Variables.radiusXl
            color: tile.checked ? root.activeTileColor : root.inactiveTileColor
            border.width: tile.checked ? 1 : 0
            border.color: Qt.alpha(Theme.primary, 0.28)
            scale: tile.pressed ? 0.96 : (tile.containsMouse ? 1.025 : 1)

            Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on radius { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.05 } }
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: tile.wide ? 18 : 0
                anchors.rightMargin: tile.wide ? 14 : 0
                spacing: 10

                ShellIcon {
                    Layout.alignment: tile.wide ? Qt.AlignVCenter : Qt.AlignCenter
                    Layout.leftMargin: tile.wide ? 0 : 0
                    iconName: tile.iconName
                    iconColor: tile.checked ? Theme.primaryContainerForeground : Theme.backgroundForeground
                    implicitSize: tile.wide ? 22 : 24
                }

                Column {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    visible: tile.wide
                    spacing: 2

                    Text {
                        width: parent.width
                        text: tile.label
                        color: tile.checked ? Theme.primaryContainerForeground : Theme.backgroundForeground
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }

                    Text {
                        width: parent.width
                        text: tile.detail
                        color: tile.checked
                            ? Qt.alpha(Theme.primaryContainerForeground, 0.76)
                            : Qt.alpha(Theme.surfaceVariantForeground, 0.88)
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }

    component VerticalLevel: Item {
        id: level

        required property string iconName
        required property string label
        required property real value
        property bool compact: false
        signal levelChanged(real value)

        implicitWidth: compact ? 42 : 54
        implicitHeight: compact ? 112 : 238

        Rectangle {
            id: rail
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            width: 28
            height: parent.height - 40
            radius: width / 2
            color: Qt.alpha(Theme.surfaceContainerHighest, 0.82)
            clip: true

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: parent.height * Math.max(0, Math.min(1, level.value))
                radius: rail.radius
                color: Qt.alpha(Theme.primary, 0.92)

                Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            }

            MouseArea {
                anchors.fill: parent
                onPressed: mouse => level.levelChanged(1 - mouse.y / height)
                onPositionChanged: mouse => {
                    if (pressed)
                        level.levelChanged(1 - mouse.y / height)
                }
            }
        }

        ShellIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            iconName: level.iconName
            iconColor: Theme.primary
            implicitSize: 18
        }
    }

    collapsedContent: Component {
        Item {
            id: collapsedRoot
            implicitWidth: collapsedRow.implicitWidth + root.surfacePaddingX * 2
            implicitHeight: collapsedRow.implicitHeight + root.surfacePaddingY * 2

            RectangularShadow {
                anchors.fill: surface
                radius: surface.radius
                blur: 6
                spread: 1
                offset: Qt.vector2d(0, 4)
                color: Qt.alpha(Theme.shadow, 0.3)
                cached: true
            }

            Rectangle {
                id: surface
                anchors.fill: parent
                radius: root.surfaceRadius
                color: Qt.alpha(Theme.surfaceContainerHigh, 0.7)
            }

            Row {
                id: collapsedRow
                anchors.centerIn: parent
                spacing: 6

                ShellIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: ControlCenterState.wifiConnected
                        ? "network-wireless-signal-excellent-symbolic"
                        : "network-wireless-offline-symbolic"
                    iconColor: ControlCenterState.wifiConnected ? root.connectedTint : Theme.surfaceVariantForeground
                    implicitSize: 16
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(64, implicitWidth)
                    text: root.ellipsize(ControlCenterState.wifiName, 10)
                    color: ControlCenterState.wifiConnected ? root.connectedTint : Theme.surfaceVariantForeground
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 13
                    color: Qt.alpha(Theme.outlineVariant, 0.5)
                }

                ShellIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: ControlCenterState.bluetoothConnected
                        ? "bluetooth-active-symbolic"
                        : "bluetooth-disabled-symbolic"
                    iconColor: ControlCenterState.bluetoothConnected ? root.connectedTint : Theme.surfaceVariantForeground
                    implicitSize: 16
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(54, implicitWidth)
                    text: root.ellipsize(ControlCenterState.bluetoothName, 8)
                    color: ControlCenterState.bluetoothConnected ? root.connectedTint : Theme.surfaceVariantForeground
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    content: Component {
        ColumnLayout {
            anchors.fill: parent
            spacing: Variables.spaceMd

            RowLayout {
                Layout.fillWidth: true

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Quick settings"
                        color: Theme.backgroundForeground
                        font.pixelSize: 19
                        font.weight: Font.DemiBold
                        renderType: Text.NativeRendering
                    }

                    Text {
                        text: "Connected and ready"
                        color: Theme.surfaceVariantForeground
                        font.pixelSize: 11
                        renderType: Text.NativeRendering
                    }
                }

                StatusPill {
                    iconName: "network-wireless-signal-excellent-symbolic"
                    statusText: ControlCenterState.wifiConnected ? "Online" : "Offline"
                    active: ControlCenterState.wifiConnected
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Variables.spaceMd

                VerticalLevel {
                    Layout.alignment: Qt.AlignTop
                    iconName: "display-brightness-symbolic"
                    label: "Brightness"
                    value: ControlCenterState.brightness
                    onLevelChanged: value => ControlCenterState.setBrightness(value)
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    color: Qt.alpha(Theme.outlineVariant, 0.44)
                }

                Column {
                    Layout.fillWidth: true
                    spacing: Variables.spaceSm

                    Row {
                        spacing: Variables.spaceSm

                        ExpressiveTile {
                            wide: true
                            prominent: true
                            checked: ControlCenterState.wifiConnected
                            iconName: ControlCenterState.wifiConnected
                                ? "network-wireless-signal-excellent-symbolic"
                                : "network-wireless-offline-symbolic"
                            label: "Wi-Fi"
                            detail: root.ellipsize(ControlCenterState.wifiName, 22)
                            onTriggered: ControlCenterState.toggleWifi()
                        }

                        ExpressiveTile {
                            checked: ControlCenterState.bluetoothEnabled
                            iconName: ControlCenterState.bluetoothConnected
                                ? "bluetooth-active-symbolic"
                                : "bluetooth-disabled-symbolic"
                            onTriggered: ControlCenterState.toggleBluetooth()
                        }
                    }

                    Row {
                        spacing: Variables.spaceSm

                        ExpressiveTile {
                            wide: true
                            checked: ControlCenterState.darkModeEnabled
                            iconName: ControlCenterState.darkModeEnabled ? "weather-clear-night-symbolic" : "weather-clear-symbolic"
                            label: ControlCenterState.darkModeEnabled ? "Dark mode" : "Light mode"
                            detail: "Appearance"
                            onTriggered: ControlCenterState.toggleDarkMode()
                        }

                        ExpressiveTile {
                            checked: ControlCenterState.caffeineEnabled
                            iconName: "caffeine-symbolic"
                            onTriggered: ControlCenterState.toggleCaffeine()
                        }
                    }

                    Row {
                        spacing: Variables.spaceSm

                        ExpressiveTile {
                            checked: ControlCenterState.nightLightEnabled
                            iconName: "nightlight-symbolic"
                            onTriggered: ControlCenterState.toggleNightLight()
                        }

                        ExpressiveTile {
                            wide: true
                            checked: root.showMoreControls
                            iconName: root.showMoreControls ? "go-up-symbolic" : "go-down-symbolic"
                            label: root.showMoreControls ? "Less controls" : "More controls"
                            detail: root.showMoreControls ? "Hide sound controls" : "Volume and microphone"
                            onTriggered: root.showMoreControls = !root.showMoreControls
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: root.showMoreControls ? 132 : 0
                visible: height > 0
                clip: true
                radius: Variables.radiusXl
                color: Qt.alpha(Theme.surfaceContainerLowest, 0.72)

                Behavior on Layout.preferredHeight {
                    NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: Variables.spaceMd
                    spacing: Variables.spaceLg

                    VerticalLevel {
                        Layout.alignment: Qt.AlignVCenter
                        compact: true
                        iconName: "audio-volume-high-symbolic"
                        label: "Volume"
                        value: ControlCenterState.volume
                        onLevelChanged: value => ControlCenterState.setVolume(value)
                    }

                    VerticalLevel {
                        Layout.alignment: Qt.AlignVCenter
                        compact: true
                        iconName: "microphone-sensitivity-high-symbolic"
                        label: "Microphone"
                        value: ControlCenterState.microphone
                        onLevelChanged: value => ControlCenterState.setMicrophone(value)
                    }

                    Column {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 6

                        Text {
                            text: "Sound controls"
                            color: Theme.backgroundForeground
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            renderType: Text.NativeRendering
                        }

                        Text {
                            width: parent.width
                            text: "Volume and microphone are ready for their service bindings."
                            color: Theme.surfaceVariantForeground
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }
        }
    }
}
