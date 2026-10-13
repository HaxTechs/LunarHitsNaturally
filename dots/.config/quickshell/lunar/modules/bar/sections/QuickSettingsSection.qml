pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

import "../../../components"
import "../../../components/nav"
import "../../../components/shapes"
import "../../.."
import "../../../theme"

DynamicShape {
    id: root

    property var screenModel: null
    readonly property var hyprMonitor: screenModel ? Hyprland.monitorFor(screenModel) : null
    readonly property bool isFocusedMonitor: (hyprMonitor && Hyprland.focusedMonitor)
        ? (hyprMonitor.id === Hyprland.focusedMonitor.id)
        : (screenModel === Quickshell.screens[0])

    property bool showMoreControls: true
    property bool powerMenuOpen: false

    readonly property int surfacePaddingX: 7
    readonly property int surfacePaddingY: 3
    readonly property int surfaceRadius: Variables.radiusXl
    readonly property color activeTileColor: Qt.alpha(Theme.primaryContainer, 0.88)
    readonly property color inactiveTileColor: Qt.alpha(Theme.surfaceContainerHigh, 0.65)
    readonly property color hoverTileColor: Qt.alpha(Theme.surfaceContainerHighest, 0.85)
    readonly property color activeShapeColor: ControlCenterState.darkModeEnabled
        ? Theme.primary
        : Theme.primaryFixedDim
    readonly property color activeIconColor: ControlCenterState.darkModeEnabled
        ? Theme.primaryForeground
        : Theme.primaryFixedForeground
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

    expandedWidth: 346
    expandedHeight: root.powerMenuOpen ? 354 : 288
    expandedRadius: Variables.radiusPanelLarge
    expandedContentMargins: 14

    onExpandedHeightChanged: {
        if (PopupState.activeShape === "quick-settings")
            PopupState.activeExtraHeight = root.expandedHeight + root.dropGap
    }

    // Glassy backdrop blur - matches ClockSection and QuickNoteSection
    shapeColor: Qt.alpha(Theme.secondaryContainer, 0.36)
    dropGap: Variables.spaceDshape
    animationDuration: 420
    openEasing: Easing.OutBack
    bounceOvershoot: 1.15

    onOpened: PopupState.open("quick-settings", root.anchorX, root.expandedHeight + root.dropGap)
    onClosed: {
        root.showMoreControls = false
        root.powerMenuOpen = false
        if (PopupState.activeShape === "quick-settings")
            PopupState.close()
    }

    Connections {
        target: PopupState

        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "quick-settings")
                root.close()
        }

        function onShapeRequested(shape) {
            if (shape === "quick-settings" && root.isFocusedMonitor)
                root.toggle()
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

    // Expressive Tile Component with Fluid Morphing & Shaped Icon Badge
    component ExpressiveTile: Item {
        id: tile

        required property string iconName
        property string shapeKey: "circle"
        property string label: ""
        property string detail: ""
        property bool checked: false
        property real weight: 3.0
        property real rowWidth: 290
        property real spacing: 7
        signal triggered()

        height: 54
        width: Math.max(46, Math.round((tile.rowWidth - 2 * tile.spacing) * (tile.weight / 9.0)))

        Behavior on width {
            NumberAnimation {
                duration: 320
                easing.type: Easing.OutBack
                easing.overshoot: 1.06
            }
        }

        readonly property bool isWide: tile.weight >= 3.4
        property real wideProgress: tile.isWide ? 1.0 : 0.0

        Behavior on wideProgress {
            NumberAnimation {
                duration: 240
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            id: tileSurface
            anchors.fill: parent
            radius: tile.weight >= 3.8
                ? height / 2
                : (tile.weight >= 2.8 ? 18 : height / 2)
            color: tile.checked
                ? root.activeTileColor
                : (tileMouse.containsMouse ? root.hoverTileColor : root.inactiveTileColor)
            border.width: 0
            scale: tileMouse.pressed ? 0.94 : (tileMouse.containsMouse ? 1.025 : 1.0)
            clip: true

            Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on radius { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.05 } }
            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

            MouseArea {
                id: tileMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: tile.triggered()
            }

            // Icon Wrapper with bright Circle / Square shape when active
            Item {
                id: iconBadge
                width: 34
                height: 34
                anchors.verticalCenter: parent.verticalCenter
                x: Math.round(10 * tile.wideProgress + ((parent.width - width) / 2) * (1.0 - tile.wideProgress))

                Rectangle {
                    anchors.fill: parent
                    radius: tile.shapeKey === "square" ? 10 : width / 2
                    color: root.activeShapeColor
                    border.width: 0
                    opacity: tile.checked ? 1.0 : 0.0
                    scale: tile.checked ? 1.0 : 0.45

                    Behavior on radius {
                        NumberAnimation {
                            duration: 220
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: 280
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.3
                        }
                    }
                }

                ShellIcon {
                    anchors.centerIn: parent
                    iconName: tile.iconName
                    iconColor: tile.checked ? root.activeIconColor : Theme.backgroundForeground
                    fill: tile.checked ? 1.0 : 0.0
                    implicitSize: 17

                    Behavior on iconColor {
                        ColorAnimation { duration: 160 }
                    }
                }
            }

            // Labels (visible when wide)
            Column {
                anchors.left: iconBadge.right
                anchors.leftMargin: 8
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                opacity: tile.isWide ? 1.0 : 0.0
                visible: opacity > 0

                Behavior on opacity { NumberAnimation { duration: 180 } }

                Text {
                    width: parent.width
                    text: tile.label
                    color: tile.checked ? Theme.primaryContainerForeground : Theme.backgroundForeground
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }

                Text {
                    width: parent.width
                    text: tile.detail
                    color: tile.checked
                        ? Qt.alpha(Theme.primaryContainerForeground, 0.78)
                        : Qt.alpha(Theme.surfaceVariantForeground, 0.85)
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    // Collapsed Content (Bar Pill)
    collapsedContent: Component {
        Item {
            id: collapsedRoot
            implicitWidth: collapsedRow.implicitWidth + (root.surfacePaddingX * 2)
            implicitHeight: collapsedRow.implicitHeight + (root.surfacePaddingY * 2)

            RectangularShadow {
                anchors.fill: surface
                radius: surface.radius
                blur: 5
                spread: 1
                offset: Qt.vector2d(0, 4)
                color: Qt.alpha(Theme.shadow, 0.22)
                cached: true
            }

            Rectangle {
                id: surface
                anchors.fill: parent
                radius: root.surfaceRadius
                color: Qt.alpha(Theme.secondaryContainer, 0.36)
                border.width: 1
                border.color: Qt.alpha(Theme.outlineVariant, 0.18)
            }

            RowLayout {
                id: collapsedRow
                anchors.fill: parent
                anchors.leftMargin: root.surfacePaddingX + 2
                anchors.rightMargin: root.surfacePaddingX + 2
                anchors.topMargin: root.surfacePaddingY
                anchors.bottomMargin: root.surfacePaddingY
                spacing: 7

                // 1. Wi-Fi: Icon + Connected Network Name (truncated)
                RowLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4

                    ShellIcon {
                        Layout.alignment: Qt.AlignVCenter
                        iconName: ControlCenterState.wifiConnected
                            ? "wifi"
                            : "wifi_off"
                        iconColor: ControlCenterState.wifiConnected ? root.connectedTint : Qt.alpha(Theme.surfaceVariantForeground, 0.6)
                        fill: ControlCenterState.wifiConnected ? 1.0 : 0.0
                        implicitSize: 15
                    }

                    Text {
                        Layout.alignment: Qt.AlignVCenter
                        visible: ControlCenterState.wifiConnected && ControlCenterState.wifiName.length > 0 && ControlCenterState.wifiName !== "Wi-Fi off"
                        text: root.ellipsize(ControlCenterState.wifiName, 12)
                        color: root.connectedTint
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                }

                // Divider before Bluetooth
                Rectangle {
                    Layout.alignment: Qt.AlignVCenter
                    visible: ControlCenterState.bluetoothEnabled || ControlCenterState.bluetoothConnected
                    width: 1
                    height: 12
                    color: Qt.alpha(Theme.outlineVariant, 0.30)
                }

                // 2. Bluetooth: Icon + Connected Device Name (truncated)
                RowLayout {
                    Layout.alignment: Qt.AlignVCenter
                    visible: ControlCenterState.bluetoothEnabled
                    spacing: 4

                    ShellIcon {
                        Layout.alignment: Qt.AlignVCenter
                        iconName: ControlCenterState.bluetoothConnected
                            ? "bluetooth_connected"
                            : "bluetooth_disabled"
                        iconColor: ControlCenterState.bluetoothConnected ? root.connectedTint : Qt.alpha(Theme.surfaceVariantForeground, 0.6)
                        fill: ControlCenterState.bluetoothConnected ? 1.0 : 0.0
                        implicitSize: 15
                    }

                    Text {
                        Layout.alignment: Qt.AlignVCenter
                        visible: ControlCenterState.bluetoothConnected && ControlCenterState.bluetoothName.length > 0 && ControlCenterState.bluetoothName !== "Not connected" && ControlCenterState.bluetoothName !== "Bluetooth off"
                        text: root.ellipsize(ControlCenterState.bluetoothName, 10)
                        color: root.connectedTint
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                }

                // Divider before extra controls
                Rectangle {
                    Layout.alignment: Qt.AlignVCenter
                    width: 1
                    height: 12
                    color: Qt.alpha(Theme.outlineVariant, 0.30)
                }

                // 3. Audio Volume Status Icon
                ShellIcon {
                    Layout.alignment: Qt.AlignVCenter
                    iconName: ControlCenterState.muted
                        ? "volume_off"
                        : (ControlCenterState.volume > 0.5 ? "volume_up" : "volume_down")
                    iconColor: ControlCenterState.muted ? Theme.error : Theme.surfaceForeground
                    fill: !ControlCenterState.muted ? 1.0 : 0.0
                    implicitSize: 15
                }

                // 4. Caffeine Status Icon (shows as icon when active)
                ShellIcon {
                    Layout.alignment: Qt.AlignVCenter
                    visible: ControlCenterState.caffeineEnabled
                    iconName: "caffeine-symbolic"
                    iconColor: Theme.primary
                    implicitSize: 13
                }

                // 5. Night Light Status Icon (shows as icon when active)
                ShellIcon {
                    Layout.alignment: Qt.AlignVCenter
                    visible: ControlCenterState.nightLightEnabled
                    iconName: "bedtime"
                    fill: 1.0
                    iconColor: "#ffbe6f"
                    implicitSize: 13
                }
            }
        }
    }

    // Expanded Content (Material 3 Expressive Panel)
    content: Component {
        Column {
            anchors.fill: parent
            spacing: 9

            // ─── Top Utility Header & Power Menu Section ──────────────────────
            Column {
                width: parent.width
                spacing: 8

                Item {
                    width: parent.width
                    height: 30

                    // Left: Settings Button -> Opens Command Center on Settings Page
                    Rectangle {
                        id: settingsBtn
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        height: 30
                        width: settingsBtnRow.implicitWidth + 20
                        radius: 10
                        color: settingsMouse.containsMouse
                            ? Qt.alpha(Theme.secondaryContainer, 0.88)
                            : Qt.alpha(Theme.surfaceContainerHighest, 0.68)
                        scale: settingsMouse.pressed ? 0.94 : (settingsMouse.containsMouse ? 1.03 : 1.0)

                        Behavior on color { ColorAnimation { duration: 150 } }
                        Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                        MouseArea {
                            id: settingsMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const monName = root.hyprMonitor?.name || ""
                                root.close()
                                CommandCenterState.openOnMonitor("settings", monName)
                            }
                        }

                        Row {
                            id: settingsBtnRow
                            anchors.centerIn: parent
                            spacing: 6

                            ShellIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "settings"
                                implicitSize: 15
                                fill: settingsMouse.containsMouse ? 1.0 : 0.0
                                iconColor: settingsMouse.containsMouse
                                    ? Theme.secondaryContainerForeground
                                    : Theme.backgroundForeground
                                rotation: settingsMouse.containsMouse ? 45 : 0

                                Behavior on rotation {
                                    NumberAnimation { duration: 220; easing.type: Easing.OutBack }
                                }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Settings"
                                color: settingsMouse.containsMouse
                                    ? Theme.secondaryContainerForeground
                                    : Theme.backgroundForeground
                                font.pixelSize: 11
                                font.weight: Font.SemiBold
                                renderType: Text.NativeRendering
                            }
                        }
                    }

                    // Right: Power / IO Button -> Toggles Inline Power Menu
                    Rectangle {
                        id: powerBtn
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 30
                        height: 30
                        radius: 15
                        color: root.powerMenuOpen
                            ? Theme.error
                            : (powerMouse.containsMouse
                                ? Qt.alpha(Theme.errorContainer, 0.88)
                                : Qt.alpha(Theme.errorContainer, 0.52))
                        scale: powerMouse.pressed ? 0.92 : (powerMouse.containsMouse ? 1.05 : 1.0)

                        Behavior on color { ColorAnimation { duration: 160 } }
                        Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                        MouseArea {
                            id: powerMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.powerMenuOpen = !root.powerMenuOpen
                        }

                        ShellIcon {
                            anchors.centerIn: parent
                            iconName: "power_settings_new"
                            implicitSize: 16
                            iconColor: root.powerMenuOpen
                                ? Theme.errorForeground
                                : Theme.error
                        }
                    }
                }

                // Expandable Power Menu Tray
                Item {
                    width: parent.width
                    height: root.powerMenuOpen ? 58 : 0
                    opacity: root.powerMenuOpen ? 1.0 : 0.0
                    visible: height > 0
                    clip: true

                    Behavior on height {
                        NumberAnimation {
                            duration: 280
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.08
                        }
                    }
                    Behavior on opacity {
                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: 16
                        color: Qt.alpha(Theme.surfaceContainerLowest, 0.58)

                        Row {
                            id: pwrRow
                            anchors.centerIn: parent
                            spacing: 6
                            readonly property real btnWidth: Math.floor((parent.width - 12 - (3 * spacing)) / 4)

                            Repeater {
                                model: [
                                    { icon: "lock", label: "Lock", cmd: "pidof hyprlock || hyprlock", destructive: false },
                                    { icon: "bedtime", label: "Sleep", cmd: "systemctl suspend || loginctl suspend", destructive: false },
                                    { icon: "restart_alt", label: "Reboot", cmd: "systemctl reboot || loginctl reboot", destructive: false },
                                    { icon: "power_settings_new", label: "Shut down", cmd: "systemctl poweroff || loginctl poweroff", destructive: true }
                                ]

                                delegate: Rectangle {
                                    id: pwrBtn
                                    required property var modelData
                                    width: pwrRow.btnWidth
                                    height: 46
                                    radius: 12
                                    color: pwrMouse.containsMouse
                                        ? (pwrBtn.modelData.destructive ? Theme.error : Qt.alpha(Theme.surfaceContainerHighest, 0.92))
                                        : (pwrBtn.modelData.destructive ? Qt.alpha(Theme.errorContainer, 0.55) : Qt.alpha(Theme.surfaceContainerHigh, 0.6))
                                    border.width: 0
                                    scale: pwrMouse.pressed ? 0.94 : (pwrMouse.containsMouse ? 1.03 : 1.0)

                                    Behavior on color { ColorAnimation { duration: 150 } }
                                    Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                                    MouseArea {
                                        id: pwrMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            root.close()
                                            Quickshell.execDetached(["sh", "-c", pwrBtn.modelData.cmd])
                                        }
                                    }

                                    Column {
                                        anchors.centerIn: parent
                                        spacing: 2

                                        ShellIcon {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            iconName: pwrBtn.modelData.icon
                                            implicitSize: 16
                                            fill: pwrMouse.containsMouse ? 1.0 : 0.0
                                            iconColor: pwrBtn.modelData.destructive
                                                ? (pwrMouse.containsMouse ? Theme.errorForeground : Theme.error)
                                                : Theme.backgroundForeground
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: pwrBtn.modelData.label
                                            color: pwrBtn.modelData.destructive
                                                ? (pwrMouse.containsMouse ? Theme.errorForeground : Theme.error)
                                                : Qt.alpha(Theme.backgroundForeground, 0.85)
                                            font.pixelSize: 10
                                            font.weight: Font.Medium
                                            renderType: Text.NativeRendering
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Subtle separator line between Header/Power section and Cards
                Rectangle {
                    width: parent.width
                    height: 1
                    color: Qt.alpha(Theme.outlineVariant, 0.22)
                }
            }

            // ─── Compact Cards Section ────────────────────────────────────────
            Column {
                width: parent.width
                spacing: 7

                // Row 1: Wi-Fi, Bluetooth, Caffeine
                Row {
                    id: row1
                    width: parent.width
                    spacing: 7

                    ExpressiveTile {
                        rowWidth: row1.width
                        spacing: row1.spacing
                        weight: root.r1Weights[0]
                        shapeKey: "circle"
                        checked: ControlCenterState.wifiConnected
                        iconName: ControlCenterState.wifiConnected
                            ? "wifi"
                            : "wifi_off"
                        label: "Wi-Fi"
                        detail: ControlCenterState.wifiConnected ? "Connected" : "Disconnected"
                        onTriggered: ControlCenterState.toggleWifi()
                    }

                    ExpressiveTile {
                        rowWidth: row1.width
                        spacing: row1.spacing
                        weight: root.r1Weights[1]
                        shapeKey: "square"
                        checked: ControlCenterState.bluetoothEnabled
                        iconName: ControlCenterState.bluetoothConnected
                            ? "bluetooth_connected"
                            : "bluetooth_disabled"
                        label: "Bluetooth"
                        detail: root.ellipsize(ControlCenterState.bluetoothName || "Enabled", 18)
                        onTriggered: ControlCenterState.toggleBluetooth()
                    }

                    ExpressiveTile {
                        rowWidth: row1.width
                        spacing: row1.spacing
                        weight: root.r1Weights[2]
                        shapeKey: "square"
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
                    spacing: 7

                    ExpressiveTile {
                        rowWidth: row2.width
                        spacing: row2.spacing
                        weight: root.r2Weights[0]
                        shapeKey: "circle"
                        checked: ControlCenterState.muted
                        iconName: ControlCenterState.muted
                            ? "volume_off"
                            : "volume_up"
                        label: "Mute"
                        detail: ControlCenterState.muted ? "Muted" : "Active"
                        onTriggered: AudioState.toggleMute()
                    }

                    ExpressiveTile {
                        rowWidth: row2.width
                        spacing: row2.spacing
                        weight: root.r2Weights[1]
                        shapeKey: "square"
                        checked: ControlCenterState.darkModeEnabled
                        iconName: ControlCenterState.darkModeEnabled
                            ? "dark_mode"
                            : "light_mode"
                        label: "Dark mode"
                        detail: "Theme"
                        onTriggered: ControlCenterState.toggleDarkMode()
                    }

                    ExpressiveTile {
                        rowWidth: row2.width
                        spacing: row2.spacing
                        weight: root.r2Weights[2]
                        shapeKey: "circle"
                        checked: ControlCenterState.nightLightEnabled
                        iconName: "bedtime"
                        label: "Night light"
                        detail: "Warm filter"
                        onTriggered: ControlCenterState.toggleNightLight()
                    }
                }
            }

            // ─── Bottom: Standalone Horizontal Sliders (-6px height) ──────────
            LunarSlider {
                width: parent.width
                trackHeight: 40
                thumbSize: 28
                iconName: "brightness_medium"
                value: ControlCenterState.brightness
                onValueModified: val => ControlCenterState.setBrightness(val)
            }

            LunarSlider {
                width: parent.width
                trackHeight: 40
                thumbSize: 28
                iconName: ControlCenterState.muted ? "volume_off" : "volume_up"
                value: ControlCenterState.volume
                onValueModified: val => AudioState.setVolume(val)
            }
        }
    }
}
