pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import "../../../components"
import "../../../components/nav"
import "../../.."
import "../../../theme"

DynamicShape {
    id: root

    property bool showMoreControls: true

    readonly property int surfacePaddingX: 7
    readonly property int surfacePaddingY: 3
    readonly property int surfaceRadius: Variables.radiusXl
    readonly property color activeTileColor: Qt.alpha(Theme.primaryContainer, 0.88)
    readonly property color inactiveTileColor: Qt.alpha(Theme.surfaceContainerHigh, 0.65)
    readonly property color hoverTileColor: Qt.alpha(Theme.surfaceContainerHighest, 0.85)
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

    expandedWidth: 418
    expandedHeight: 248
    expandedRadius: Variables.radiusPanelLarge
    expandedContentMargins: Variables.spaceLg

    // Glassy backdrop blur - matches ClockSection and QuickNoteSection
    shapeColor: Qt.alpha(Theme.surfaceContainerHigh, 0.45)
    dropGap: Variables.spaceDshape
    animationDuration: 420
    openEasing: Easing.OutBack
    bounceOvershoot: 1.15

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

    // Dynamic Morphing Weights for Option B (State-driven Expressive Grid)
    // Row 1: Wi-Fi, Bluetooth, Caffeine (sum is always 9.0)
    readonly property var r1Weights: {
        const wifi = ControlCenterState.wifiConnected
        const bt = ControlCenterState.bluetoothEnabled
        const caf = ControlCenterState.caffeineEnabled

        if (wifi && !bt && !caf) return [4.0, 3.0, 2.0]
        if (bt && !wifi && !caf) return [3.0, 4.0, 2.0]
        if (caf && !wifi && !bt) return [2.0, 3.0, 4.0]
        if (wifi && bt && !caf)  return [3.5, 3.5, 2.0]
        if (wifi && caf && !bt)  return [3.5, 2.0, 3.5]
        if (bt && caf && !wifi)  return [2.0, 3.5, 3.5]
        if (wifi && bt && caf)   return [3.0, 3.0, 3.0]
        return [4.0, 3.0, 2.0] // default image layout
    }

    // Row 2: Mute/Audio, Dark Mode, Night Light (sum is always 9.0)
    readonly property var r2Weights: {
        const mute = ControlCenterState.muted
        const dark = ControlCenterState.darkModeEnabled
        const night = ControlCenterState.nightLightEnabled

        if (night && !dark && !mute) return [2.0, 3.0, 4.0]
        if (dark && !night && !mute) return [2.0, 4.0, 3.0]
        if (mute && !dark && !night) return [4.0, 3.0, 2.0]
        if (night && dark && !mute)  return [2.0, 3.5, 3.5]
        if (night && mute && !dark)  return [3.5, 2.0, 3.5]
        if (dark && mute && !night)  return [3.5, 3.5, 2.0]
        if (night && dark && mute)   return [3.0, 3.0, 3.0]
        return [2.0, 3.0, 4.0] // default image layout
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

    // Expressive Tile Component with Fluid Morphing
    component ExpressiveTile: Item {
        id: tile

        required property string iconName
        property string label: ""
        property string detail: ""
        property bool checked: false
        property real weight: 3.0
        property real rowWidth: 290
        property real spacing: 9
        signal triggered()

        height: 74
        width: Math.max(48, Math.round((tile.rowWidth - 2 * tile.spacing) * (tile.weight / 9.0)))

        Behavior on width {
            NumberAnimation {
                duration: 320
                easing.type: Easing.OutBack
                easing.overshoot: 1.06
            }
        }

        readonly property bool isWide: tile.weight >= 3.4

        Rectangle {
            id: tileSurface
            anchors.fill: parent
            radius: tile.weight >= 3.8
                ? height / 2
                : (tile.weight >= 2.8 ? 22 : height / 2)
            color: tile.checked
                ? root.activeTileColor
                : (tileMouse.containsMouse ? root.hoverTileColor : root.inactiveTileColor)
            border.width: 1
            border.color: tile.checked
                ? Qt.alpha(Theme.primary, 0.40)
                : Qt.alpha(Theme.outlineVariant, 0.30)
            scale: tileMouse.pressed ? 0.94 : (tileMouse.containsMouse ? 1.025 : 1.0)
            clip: true

            Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on radius { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.05 } }
            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            Behavior on border.color { ColorAnimation { duration: 180 } }

            MouseArea {
                id: tileMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: tile.triggered()
            }

            // Wide Layout: Left Icon + Labels
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 12
                spacing: 10
                opacity: tile.isWide ? 1.0 : 0.0
                visible: opacity > 0

                Behavior on opacity { NumberAnimation { duration: 180 } }

                ShellIcon {
                    Layout.alignment: Qt.AlignVCenter
                    iconName: tile.iconName
                    iconColor: tile.checked ? Theme.primaryContainerForeground : Theme.backgroundForeground
                    implicitSize: 22
                }

                Column {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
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
                            ? Qt.alpha(Theme.primaryContainerForeground, 0.78)
                            : Qt.alpha(Theme.surfaceVariantForeground, 0.88)
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                }
            }

            // Compact / Square / Narrow Layout: Centered Icon
            ShellIcon {
                anchors.centerIn: parent
                iconName: tile.iconName
                iconColor: tile.checked ? Theme.primaryContainerForeground : Theme.backgroundForeground
                implicitSize: tile.weight >= 2.8 ? 24 : 20
                opacity: tile.isWide ? 0.0 : 1.0
                visible: opacity > 0

                Behavior on opacity { NumberAnimation { duration: 180 } }
                Behavior on iconColor { ColorAnimation { duration: 180 } }
            }
        }
    }

    // Vertical Capsule Slider (Positioned on the Left Side)
    component ExpressiveCapsuleSlider: Item {
        id: slider

        required property string iconName
        required property real value
        signal valueModified(real newValue)

        width: 66
        height: 158

        property real directValue: slider.value
        property real visualValue: sliderMouse.pressed ? slider.directValue : slider.value

        Behavior on visualValue {
            enabled: !sliderMouse.pressed
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }

        Rectangle {
            id: trackSurface
            anchors.fill: parent
            radius: width / 2
            clip: true
            color: sliderMouse.containsMouse ? Qt.alpha(Theme.surfaceContainerHighest, 0.82) : Qt.alpha(Theme.surfaceContainerHigh, 0.65)
            border.width: 1
            border.color: sliderMouse.pressed ? Qt.alpha(Theme.primary, 0.50) : Qt.alpha(Theme.outlineVariant, 0.32)
            scale: sliderMouse.pressed ? 0.98 : 1.0

            Behavior on color { ColorAnimation { duration: 180 } }
            Behavior on border.color { ColorAnimation { duration: 180 } }
            Behavior on scale { NumberAnimation { duration: 120 } }

            // Active progressive fill
            Rectangle {
                id: activeFill
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: Math.max(0, Math.min(parent.height, parent.height * slider.visualValue))
                color: Qt.alpha(Theme.primaryContainer, 0.92)
                radius: parent.radius
            }

            // Tactile divider hairline / thumb
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.max(3, Math.min(parent.height - 5, parent.height * (1.0 - slider.visualValue) - 1))
                width: parent.width - 12
                height: sliderMouse.pressed ? 3 : 2
                radius: 1.5
                color: Qt.alpha(Theme.backgroundForeground, sliderMouse.pressed ? 0.75 : 0.45)
                visible: slider.visualValue > 0.02 && slider.visualValue < 0.98

                Behavior on height { NumberAnimation { duration: 120 } }
                Behavior on color { ColorAnimation { duration: 120 } }
            }

            // Percentage readout on hover or drag
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: capsuleIcon.top
                anchors.bottomMargin: 4
                text: Math.round(slider.visualValue * 100) + "%"
                color: slider.visualValue > 0.35 ? Theme.primaryContainerForeground : Theme.backgroundForeground
                font.pixelSize: 10
                font.weight: Font.DemiBold
                opacity: (sliderMouse.containsMouse || sliderMouse.pressed) ? 1.0 : 0.0
                renderType: Text.NativeRendering

                Behavior on opacity { NumberAnimation { duration: 140 } }
                Behavior on color { ColorAnimation { duration: 140 } }
            }

            // Integrated bottom icon
            ShellIcon {
                id: capsuleIcon
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 16
                iconName: slider.iconName
                implicitSize: 22
                iconColor: slider.visualValue > 0.22 ? Theme.primaryContainerForeground : Theme.backgroundForeground

                Behavior on iconColor { ColorAnimation { duration: 160 } }
            }

            MouseArea {
                id: sliderMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                function applyY(mouseY) {
                    let ratio = 1.0 - (mouseY / height)
                    let clamped = Math.max(0.0, Math.min(1.0, ratio))
                    slider.directValue = clamped
                    slider.valueModified(clamped)
                }

                onPressed: mouse => applyY(mouse.y)
                onPositionChanged: mouse => {
                    if (pressed) applyY(mouse.y)
                }
                onWheel: wheel => {
                    let step = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                    let clamped = Math.max(0.0, Math.min(1.0, slider.visualValue + step))
                    slider.directValue = clamped
                    slider.valueModified(clamped)
                }
            }
        }
    }

    // Collapsed Content (Bar Pill)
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

    // Expanded Content (Material 3 Expressive Panel)
    content: Component {
        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            // Top Header: Title + Status Pill
            RowLayout {
                Layout.fillWidth: true

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Quick settings"
                        color: Theme.backgroundForeground
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                        renderType: Text.NativeRendering
                    }

                    Text {
                        text: ControlCenterState.wifiConnected ? (ControlCenterState.wifiName || "Connected") : "Ready"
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

            // Main Expressive Grid: Slider on Left + Morphing Tile Cluster on Right
            Row {
                Layout.fillWidth: true
                spacing: 12

                // Left: Vertical Capsule Brightness Slider
                ExpressiveCapsuleSlider {
                    iconName: "display-brightness-symbolic"
                    value: ControlCenterState.brightness
                    onValueModified: val => ControlCenterState.setBrightness(val)
                }

                // Right: Two Inverted Morphing Rows
                Column {
                    id: tileCluster
                    width: parent.width - 66 - 12
                    spacing: 10

                    // Row 1: Wi-Fi, Bluetooth, Caffeine
                    Row {
                        id: row1
                        width: parent.width
                        spacing: 9

                        ExpressiveTile {
                            rowWidth: row1.width
                            spacing: row1.spacing
                            weight: root.r1Weights[0]
                            checked: ControlCenterState.wifiConnected
                            iconName: ControlCenterState.wifiConnected
                                ? "network-wireless-signal-excellent-symbolic"
                                : "network-wireless-offline-symbolic"
                            label: "Wi-Fi"
                            detail: root.ellipsize(ControlCenterState.wifiName || "Connected", 18)
                            onTriggered: ControlCenterState.toggleWifi()
                        }

                        ExpressiveTile {
                            rowWidth: row1.width
                            spacing: row1.spacing
                            weight: root.r1Weights[1]
                            checked: ControlCenterState.bluetoothEnabled
                            iconName: ControlCenterState.bluetoothConnected
                                ? "bluetooth-active-symbolic"
                                : "bluetooth-disabled-symbolic"
                            label: "Bluetooth"
                            detail: root.ellipsize(ControlCenterState.bluetoothName || "Enabled", 18)
                            onTriggered: ControlCenterState.toggleBluetooth()
                        }

                        ExpressiveTile {
                            rowWidth: row1.width
                            spacing: row1.spacing
                            weight: root.r1Weights[2]
                            checked: ControlCenterState.caffeineEnabled
                            iconName: "caffeine-symbolic"
                            label: "Awake"
                            detail: "Idle inhibit"
                            onTriggered: ControlCenterState.toggleCaffeine()
                        }
                    }

                    // Row 2: Mute/Audio, Dark Mode, Night Light
                    Row {
                        id: row2
                        width: parent.width
                        spacing: 9

                        ExpressiveTile {
                            rowWidth: row2.width
                            spacing: row2.spacing
                            weight: root.r2Weights[0]
                            checked: ControlCenterState.muted
                            iconName: ControlCenterState.muted
                                ? "audio-volume-muted-symbolic"
                                : "audio-volume-high-symbolic"
                            label: "Mute"
                            detail: ControlCenterState.muted ? "Muted" : "Active"
                            onTriggered: AudioState.toggleMute()
                        }

                        ExpressiveTile {
                            rowWidth: row2.width
                            spacing: row2.spacing
                            weight: root.r2Weights[1]
                            checked: ControlCenterState.darkModeEnabled
                            iconName: ControlCenterState.darkModeEnabled
                                ? "weather-clear-night-symbolic"
                                : "weather-clear-symbolic"
                            label: "Dark mode"
                            detail: "Theme"
                            onTriggered: ControlCenterState.toggleDarkMode()
                        }

                        ExpressiveTile {
                            rowWidth: row2.width
                            spacing: row2.spacing
                            weight: root.r2Weights[2]
                            checked: ControlCenterState.nightLightEnabled
                            iconName: "nightlight-symbolic"
                            label: "Night light"
                            detail: "Warm filter"
                            onTriggered: ControlCenterState.toggleNightLight()
                        }
                    }
                }
            }
        }
    }
}
