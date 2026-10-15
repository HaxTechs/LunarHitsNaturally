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
import "./quicksettings"

DynamicShape {
    id: root

    property var screenModel: null
    readonly property var hyprMonitor: screenModel ? Hyprland.monitorFor(screenModel) : null
    readonly property bool isFocusedMonitor: {
        if (!screenModel) return true
        const focusedName = Hyprland.focusedMonitor?.name || ""
        if (hyprMonitor && focusedName) return hyprMonitor.name === focusedName
        if (screenModel.name && focusedName) return screenModel.name === focusedName
        return Quickshell.screens.length > 0 ? (screenModel === Quickshell.screens[0]) : true
    }

    property string currentView: "main"
    property bool showMoreControls: true
    property bool powerMenuOpen: false
    property int activePowerIndex: 0

    readonly property var powerActions: [
        {
            icon: "lock",
            label: "Lock",
            cmd: "pidof hyprlock || hyprlock",
            destructive: false,
            confirm: false
        },
        {
            icon: "bedtime",
            label: "Sleep",
            cmd: "systemctl suspend || loginctl suspend",
            destructive: false,
            confirm: false
        },
        {
            icon: "restart_alt",
            label: "Reboot",
            cmd: "systemctl reboot || loginctl reboot",
            destructive: false,
            confirm: true,
            confirmTitle: "Restart System",
            confirmDesc: "Are you sure you want to restart your computer?",
            confirmText: "Restart"
        },
        {
            icon: "power_settings_new",
            label: "Shut down",
            cmd: "systemctl poweroff || loginctl poweroff",
            destructive: true,
            confirm: true,
            confirmTitle: "Shut Down",
            confirmDesc: "Are you sure you want to shut down your computer?",
            confirmText: "Shut Down"
        }
    ]

    function triggerPowerAction(index) {
        if (index < 0 || index >= root.powerActions.length) return
        const action = root.powerActions[index]
        root.close()
        if (action.confirm) {
            LunarDialog.confirm({
                title: action.confirmTitle,
                description: action.confirmDesc,
                icon: action.icon,
                confirmText: action.confirmText,
                cancelText: "Cancel",
                destructive: action.destructive,
                onAccepted: () => {
                    Quickshell.execDetached(["sh", "-c", action.cmd])
                }
            })
        } else {
            Quickshell.execDetached(["sh", "-c", action.cmd])
        }
    }

    onPowerMenuOpenChanged: {
        if (powerMenuOpen)
            root.activePowerIndex = 0
    }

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
    expandedHeight: {
        if (root.currentView === "wifi" || root.currentView === "bluetooth")
            return 390
        return root.powerMenuOpen ? 336 : 282
    }
    expandedRadius: Variables.radiusPanelLarge
    expandedContentMargins: 14

    Behavior on height {
        enabled: root.expanded
        NumberAnimation {
            duration: 260
            easing.type: Easing.OutBack
            easing.overshoot: 1.05
        }
    }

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
        root.currentView = "main"
        if (PopupState.activeShape === "quick-settings")
            PopupState.close()
    }

    Connections {
        target: PopupState

        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "quick-settings"
                && PopupState.activeShape !== "quick-settings:power"
                && PopupState.activeShape !== "quick-settings:wifi"
                && PopupState.activeShape !== "quick-settings:bluetooth")
                root.close()
        }

        function onShapeRequested(shape) {
            if (shape === "quick-settings" && root.isFocusedMonitor) {
                if (!root.expanded) {
                    root.currentView = "main"
                    root.open()
                } else if (root.currentView !== "main") {
                    root.currentView = "main"
                } else {
                    root.close()
                }
            } else if (shape === "quick-settings:power" && root.isFocusedMonitor) {
                if (!root.expanded)
                    root.open()
                root.currentView = "main"
                root.powerMenuOpen = true
            } else if (shape === "quick-settings:wifi" && root.isFocusedMonitor) {
                if (!root.expanded)
                    root.open()
                root.currentView = "wifi"
            } else if (shape === "quick-settings:bluetooth" && root.isFocusedMonitor) {
                if (!root.expanded)
                    root.open()
                root.currentView = "bluetooth"
            }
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
        property bool hasDetailView: false
        signal triggered()
        signal detailTriggered()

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
                acceptedButtons: tile.hasDetailView ? (Qt.LeftButton | Qt.RightButton) : Qt.LeftButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton && tile.hasDetailView) {
                        tile.detailTriggered()
                    } else if (tile.isWide && tile.hasDetailView) {
                        tile.detailTriggered()
                    } else {
                        tile.triggered()
                    }
                }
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

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tile.triggered()
                }
            }

            // Chevron Detail Indicator (visible when wide and hasDetailView)
            Rectangle {
                id: chevronBtn
                visible: tile.isWide && tile.hasDetailView
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                radius: 11
                color: chevronMouse.containsMouse
                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.85)
                    : "transparent"
                scale: chevronMouse.pressed ? 0.90 : (chevronMouse.containsMouse ? 1.08 : 1.0)

                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on scale { NumberAnimation { duration: 120 } }

                ShellIcon {
                    anchors.centerIn: parent
                    iconName: "chevron_right"
                    implicitSize: 15
                    iconColor: tile.checked
                        ? Theme.primaryContainerForeground
                        : Qt.alpha(Theme.backgroundForeground, 0.65)
                }

                MouseArea {
                    id: chevronMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tile.detailTriggered()
                }
            }

            // Labels (visible when wide)
            Column {
                anchors.left: iconBadge.right
                anchors.leftMargin: 8
                anchors.right: (tile.isWide && tile.hasDetailView) ? chevronBtn.left : parent.right
                anchors.rightMargin: (tile.isWide && tile.hasDetailView) ? 4 : 10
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

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggle()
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
        Item {
            anchors.fill: parent

            // Main Quick Settings View
            Item {
                id: mainView
                anchors.fill: parent
                opacity: root.currentView === "main" ? 1.0 : 0.0
                visible: opacity > 0.01
                transform: Translate {
                    x: root.currentView === "main" ? 0 : -20
                    Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                }
                Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                Column {
                    width: parent.width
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
                                font.weight: Font.DemiBold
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
                            onClicked: {
                                root.powerMenuOpen = !root.powerMenuOpen
                                if (root.powerMenuOpen) {
                                    root.activePowerIndex = 0
                                    powerFocusScope.forceActiveFocus()
                                }
                            }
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

                // Expandable Power Menu Tray (Asymmetric Inner Corner Style + Extruded Hover/Active State)
                FocusScope {
                    id: powerFocusScope
                    width: parent.width
                    height: root.powerMenuOpen ? 58 : 0
                    opacity: root.powerMenuOpen ? 1.0 : 0.0
                    visible: height > 0
                    clip: !root.powerMenuOpen || height < 56
                    focus: root.powerMenuOpen

                    onVisibleChanged: {
                        if (visible && root.powerMenuOpen)
                            forceActiveFocus()
                    }

                    Connections {
                        target: root
                        function onPowerMenuOpenChanged() {
                            if (root.powerMenuOpen)
                                powerFocusScope.forceActiveFocus()
                        }
                    }

                    Keys.onPressed: event => {
                        if (!root.powerMenuOpen) return

                        if (event.key === Qt.Key_Left || event.key === Qt.Key_H || event.key === Qt.Key_Backtab) {
                            root.activePowerIndex = (root.activePowerIndex + root.powerActions.length - 1) % root.powerActions.length
                            event.accepted = true
                        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || event.key === Qt.Key_Tab) {
                            root.activePowerIndex = (root.activePowerIndex + 1) % root.powerActions.length
                            event.accepted = true
                        } else if (event.key === Qt.Key_1) {
                            root.activePowerIndex = 0
                            event.accepted = true
                        } else if (event.key === Qt.Key_2) {
                            root.activePowerIndex = 1
                            event.accepted = true
                        } else if (event.key === Qt.Key_3) {
                            root.activePowerIndex = 2
                            event.accepted = true
                        } else if (event.key === Qt.Key_4) {
                            root.activePowerIndex = 3
                            event.accepted = true
                        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                            root.triggerPowerAction(root.activePowerIndex)
                            event.accepted = true
                        } else if (event.key === Qt.Key_Escape) {
                            root.powerMenuOpen = false
                            event.accepted = true
                        }
                    }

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

                    RowLayout {
                        id: pwrRow
                        anchors.fill: parent
                            anchors.margins: 6
                        spacing: Variables.controlSegmentGap

                        Repeater {
                            model: root.powerActions

                            delegate: Item {
                                id: pwrBtnContainer
                                required property var modelData
                                required property int index

                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.fillHeight: true

                                readonly property bool isSelected: (root.activePowerIndex === index) || pwrMouse.containsMouse
                                readonly property bool isFirst: index === 0
                                readonly property bool isLast: index === (root.powerActions.length - 1)

                                // Elevate active button so it overlaps neighbor buttons
                                z: isSelected ? 10 : 1

                                // Floating drop shadow under the extruded active button
                                RectangularShadow {
                                    anchors.fill: pwrBtn
                                    radius: pwrBtn.topLeftRadius
                                        blur: pwrBtnContainer.isSelected ? 16 : 0
                                        spread: pwrBtnContainer.isSelected ? 1 : 0
                                        offset: Qt.vector2d(0, pwrBtnContainer.isSelected ? 6 : 0)
                                        color: Qt.alpha(Theme.shadow, pwrBtnContainer.isSelected ? 0.52 : 0.0)
                                    opacity: pwrBtnContainer.isSelected ? 1.0 : 0.0
                                    scale: pwrBtn.scale
                                    transform: pwrBtn.transform
                                    cached: true

                                    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                                    Behavior on blur { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                                }

                                // Centered extruded button body: stays in place and expands outward cleanly
                                Rectangle {
                                    id: pwrBtn
                                    anchors.fill: parent

                                    scale: pwrMouse.pressed ? 0.95 : (pwrBtnContainer.isSelected ? 1.08 : 1.0)
                                    transform: Translate {
                                        y: pwrBtnContainer.isSelected ? 0 : 0
                                        Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }
                                    }

                                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }

                                    // Asymmetric Inner Corner Style:
                                    // Outer edges of first/last items use rounded 13px radius; inner edges use 5px radius.
                                    // Active/hovered item morphs to rounded 13px on all 4 corners.
                                    topLeftRadius: pwrBtnContainer.isSelected || pwrBtnContainer.isFirst ? 13 : 5
                                    bottomLeftRadius: pwrBtnContainer.isSelected || pwrBtnContainer.isFirst ? 13 : 5
                                    topRightRadius: pwrBtnContainer.isSelected || pwrBtnContainer.isLast ? 13 : 5
                                    bottomRightRadius: pwrBtnContainer.isSelected || pwrBtnContainer.isLast ? 13 : 5

                                    Behavior on topLeftRadius { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                                    Behavior on bottomLeftRadius { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                                    Behavior on topRightRadius { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                                    Behavior on bottomRightRadius { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                                    color: pwrBtnContainer.isSelected
                                        ? Theme.primary
                                        : Qt.alpha(Theme.surfaceContainerHigh, 0.68)
                                    border.width: 0

                                    Behavior on color { ColorAnimation { duration: 150 } }

                                    MouseArea {
                                        id: pwrMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onEntered: root.activePowerIndex = pwrBtnContainer.index
                                        onClicked: root.triggerPowerAction(pwrBtnContainer.index)
                                    }

                                    Column {
                                        anchors.centerIn: parent
                                        spacing: 2

                                        ShellIcon {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            iconName: pwrBtnContainer.modelData.icon
                                            implicitSize: 16
                                            fill: pwrBtnContainer.isSelected ? 1.0 : 0.0
                                            iconColor: pwrBtnContainer.isSelected
                                                ? Theme.primaryForeground
                                                : Theme.backgroundForeground

                                            Behavior on iconColor { ColorAnimation { duration: 150 } }
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: pwrBtnContainer.modelData.label
                                            color: pwrBtnContainer.isSelected
                                                ? Theme.primaryForeground
                                                : Qt.alpha(Theme.backgroundForeground, 0.85)
                                            font.pixelSize: 10
                                            font.weight: pwrBtnContainer.isSelected ? Font.DemiBold : Font.Medium
                                            renderType: Text.NativeRendering

                                            Behavior on color { ColorAnimation { duration: 150 } }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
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
                        detail: ControlCenterState.wifiConnected
                            ? (ControlCenterState.wifiName || "Connected")
                            : "Disconnected"
                        hasDetailView: true
                        onTriggered: ControlCenterState.toggleWifi()
                        onDetailTriggered: root.currentView = "wifi"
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
                        hasDetailView: true
                        onTriggered: ControlCenterState.toggleBluetooth()
                        onDetailTriggered: root.currentView = "bluetooth"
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

    // Wi-Fi Management View
    WifiManagementView {
        id: wifiView
        anchors.fill: parent
        opacity: root.currentView === "wifi" ? 1.0 : 0.0
        visible: opacity > 0.01
        transform: Translate {
            x: root.currentView === "wifi" ? 0 : 20
            Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        }
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        onBackClicked: root.currentView = "main"
    }

    // Bluetooth Management View
    BluetoothManagementView {
        id: btView
        anchors.fill: parent
        opacity: root.currentView === "bluetooth" ? 1.0 : 0.0
        visible: opacity > 0.01
        transform: Translate {
            x: root.currentView === "bluetooth" ? 0 : 20
            Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        }
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        onBackClicked: root.currentView = "main"
    }
}
}
}
