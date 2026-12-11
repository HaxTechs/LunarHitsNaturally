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

    readonly property color cpuColor: {
        const val = SystemMonitorState.cpuUsage
        if (val >= 85) return Theme.error
        if (val >= 65) return Theme.tertiary
        return Theme.primary
    }

    readonly property color ramColor: {
        const val = SystemMonitorState.ramUsage
        if (val >= 85) return Theme.error
        if (val >= 70) return Theme.tertiary
        return Theme.secondary
    }

    readonly property int surfacePaddingX: 7
    readonly property int surfacePaddingY: 3
    readonly property int surfaceRadius: Variables.radiusXl

    // ---- Positioning: horizontalAnchor/anchorX driven from BarContent ----
    horizontalAnchor: "left"
    verticalAnchor: "top"
    anchorY: root.parent ? (root.parent.height - root.collapsedHeight) / 2 : 0

    collapsedWidth: root.collapsedItem ? root.collapsedItem.implicitWidth : 126
    collapsedHeight: root.collapsedItem ? root.collapsedItem.implicitHeight : 26
    collapsedRadius: root.surfaceRadius
    collapsedContentMargins: 0

    expandedWidth: 320
    expandedHeight: 350
    expandedRadius: Variables.radiusPanel
    expandedContentMargins: Variables.spaceMd

    shapeColor: Qt.alpha(Theme.surfaceContainerHighest, 0.96)
    dropGap: Variables.spaceDshape
    animationDuration: 440
    openEasing: Easing.OutBack
    bounceOvershoot: 1.18

    onOpened: {
        SystemMonitorState.monitorExpanded = true
        PopupState.open("sysmon", root.anchorX, root.expandedHeight + root.dropGap)
    }
    onClosed: {
        SystemMonitorState.monitorExpanded = false
        if (PopupState.activeShape === "sysmon") PopupState.close()
    }

    Connections {
        target: PopupState
        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "sysmon")
                root.close()
        }
        function onShapeRequested(shape) {
            if (shape === "sysmon" && root.isFocusedMonitor)
                root.toggle()
        }
    }

    // ─── Collapsed Content (Bar Chip) ──────────────────────────────────────────
    collapsedContent: Component {
        Item {
            id: collapsedRoot
            implicitWidth: contentRow.implicitWidth + (root.surfacePaddingX * 2)
            implicitHeight: contentRow.implicitHeight + (root.surfacePaddingY * 2)

            RectangularShadow {
                anchors.fill: surface
                radius: surface.radius
                blur: 5
                spread: 1
                offset: Qt.vector2d(0, 4)
                color: Qt.alpha(Theme.shadow, 0.28)
                cached: true
            }

            Rectangle {
                id: surface
                anchors.fill: parent
                radius: root.surfaceRadius
                color: chipHover.hovered
                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.88)
                    : Qt.alpha(Theme.surfaceContainerHigh, 0.72)
                border.width: 1
                border.color: Qt.alpha(Theme.outlineVariant, chipHover.hovered ? 0.6 : 0.35)

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }

                HoverHandler { id: chipHover }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggle()
                }
            }

            RowLayout {
                id: contentRow
                anchors.fill: parent
                anchors.leftMargin: root.surfacePaddingX
                anchors.rightMargin: root.surfacePaddingX
                anchors.topMargin: root.surfacePaddingY
                anchors.bottomMargin: root.surfacePaddingY
                spacing: 6

                // CPU
                RowLayout {
                    spacing: 4
                    Layout.alignment: Qt.AlignVCenter

                    LunarIcon {
                        size: 13
                        icon: "developer_board"
                        color: root.cpuColor
                    }

                    Text {
                        text: SystemMonitorState.cpuUsageString
                        color: Theme.surfaceForeground
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }
                }

                // Vertical Separator
                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 10
                    radius: 0.5
                    color: Qt.alpha(Theme.outlineVariant, 0.45)
                    Layout.alignment: Qt.AlignVCenter
                }

                // RAM
                RowLayout {
                    spacing: 4
                    Layout.alignment: Qt.AlignVCenter

                    LunarIcon {
                        size: 13
                        icon: "memory"
                        color: root.ramColor
                    }

                    Text {
                        text: SystemMonitorState.ramUsageString
                        color: Theme.surfaceForeground
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }

    // ─── Expanded Content (Popup Card) ─────────────────────────────────────────
    content: Component {
        Item {
            id: expandedRoot
            implicitWidth: root.expandedWidth
            implicitHeight: root.expandedHeight

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: root.expandedContentMargins
                spacing: 12

                // ─── 1. Header ───────────────────────────────────────────────
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        radius: Variables.radiusMd
                        color: Qt.alpha(Theme.primary, 0.18)
                        border.width: 1
                        border.color: Qt.alpha(Theme.primary, 0.35)

                        LunarIcon {
                            anchors.centerIn: parent
                            size: 18
                            icon: "developer_board"
                            color: Theme.primary
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            text: "System Monitor"
                            color: Theme.surfaceForeground
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            font.family: Fonts.robotoFlexFamily
                            renderType: Text.NativeRendering
                        }

                        Text {
                            text: `${SystemMonitorState.cpuModel} (${SystemMonitorState.cpuCoreCount} Threads)`
                            color: Qt.alpha(Theme.surfaceForeground, 0.65)
                            font.pixelSize: 11
                            font.family: Fonts.robotoFlexFamily
                            renderType: Text.NativeRendering
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    // Live Temperature Badge
                    Rectangle {
                        visible: SystemMonitorState.cpuTempString !== ""
                        Layout.preferredHeight: 22
                        implicitWidth: tempRow.implicitWidth + 12
                        radius: 11
                        color: Qt.alpha(Theme.surfaceContainerLowest, 0.65)
                        border.width: 1
                        border.color: Qt.alpha(Theme.outlineVariant, 0.3)

                        RowLayout {
                            id: tempRow
                            anchors.centerIn: parent
                            spacing: 3

                            LunarIcon {
                                size: 12
                                icon: "device_thermostat"
                                color: Theme.tertiary
                            }

                            Text {
                                text: SystemMonitorState.cpuTempString
                                color: Theme.surfaceForeground
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                font.family: Fonts.robotoFlexFamily
                                renderType: Text.NativeRendering
                            }
                        }
                    }
                }

                // ─── 2. CPU Usage Card ───────────────────────────────────────
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 74
                    radius: Variables.radiusMd
                    color: Qt.alpha(Theme.surfaceContainerHigh, 0.65)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineVariant, 0.28)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6

                        // Title Row
                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: "CPU Load"
                                color: Theme.surfaceForeground
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                font.family: Fonts.robotoFlexFamily
                                renderType: Text.NativeRendering
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: SystemMonitorState.cpuUsageString
                                color: root.cpuColor
                                font.pixelSize: 13
                                font.weight: Font.Bold
                                font.family: Fonts.robotoFlexFamily
                                renderType: Text.NativeRendering
                            }
                        }

                        // Main Progress Track
                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: 3
                            color: Qt.alpha(Theme.surfaceContainerLowest, 0.75)

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: Math.max(0, parent.width * (SystemMonitorState.cpuUsage / 100))
                                radius: 3
                                color: root.cpuColor

                                Behavior on width {
                                    NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                                }
                                Behavior on color {
                                    ColorAnimation { duration: 250 }
                                }
                            }
                        }

                        // Per-Core Micro Bars
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            visible: SystemMonitorState.cpuCores.length > 0

                            Repeater {
                                model: SystemMonitorState.cpuCores

                                Item {
                                    id: coreItem
                                    required property int index
                                    required property int modelData

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 14

                                    RowLayout {
                                        anchors.fill: parent
                                        spacing: 4

                                        Text {
                                            text: `T${coreItem.index + 1}`
                                            color: Qt.alpha(Theme.surfaceForeground, 0.55)
                                            font.pixelSize: 9
                                            font.family: Fonts.robotoFlexFamily
                                            renderType: Text.NativeRendering
                                        }

                                        Rectangle {
                                            Layout.fillWidth: true
                                            height: 4
                                            radius: 2
                                            color: Qt.alpha(Theme.surfaceContainerLowest, 0.6)

                                            Rectangle {
                                                anchors.left: parent.left
                                                anchors.top: parent.top
                                                anchors.bottom: parent.bottom
                                                width: Math.max(0, parent.width * (coreItem.modelData / 100))
                                                radius: 2
                                                color: coreItem.modelData >= 85 ? Theme.error : (coreItem.modelData >= 65 ? Theme.tertiary : Theme.primary)

                                                Behavior on width {
                                                    NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ─── 3. Memory & Swap Card ───────────────────────────────────
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 70
                    radius: Variables.radiusMd
                    color: Qt.alpha(Theme.surfaceContainerHigh, 0.65)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineVariant, 0.28)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6

                        // Title Row
                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: "Memory"
                                color: Theme.surfaceForeground
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                font.family: Fonts.robotoFlexFamily
                                renderType: Text.NativeRendering
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: `${SystemMonitorState.ramUsedGb} / ${SystemMonitorState.ramTotalGb} (${SystemMonitorState.ramUsageString})`
                                color: root.ramColor
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                font.family: Fonts.robotoFlexFamily
                                renderType: Text.NativeRendering
                            }
                        }

                        // RAM Progress Track
                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: 3
                            color: Qt.alpha(Theme.surfaceContainerLowest, 0.75)

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: Math.max(0, parent.width * (SystemMonitorState.ramUsage / 100))
                                radius: 3
                                color: root.ramColor

                                Behavior on width {
                                    NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                                }
                                Behavior on color {
                                    ColorAnimation { duration: 250 }
                                }
                            }
                        }

                        // Swap Subline
                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: "Swap"
                                color: Qt.alpha(Theme.surfaceForeground, 0.55)
                                font.pixelSize: 10
                                font.family: Fonts.robotoFlexFamily
                                renderType: Text.NativeRendering
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: `${SystemMonitorState.swapUsedGb} / ${SystemMonitorState.swapTotalGb} (${SystemMonitorState.swapUsageString})`
                                color: Qt.alpha(Theme.surfaceForeground, 0.75)
                                font.pixelSize: 10
                                font.family: Fonts.robotoFlexFamily
                                renderType: Text.NativeRendering
                            }
                        }
                    }
                }

                // ─── 4. Top Active Apps ──────────────────────────────────────
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 56
                    radius: Variables.radiusMd
                    color: Qt.alpha(Theme.surfaceContainerHigh, 0.65)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineVariant, 0.28)
                    visible: SystemMonitorState.topProcesses.length > 0

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 4

                        Repeater {
                            model: SystemMonitorState.topProcesses.slice(0, 2)

                            RowLayout {
                                id: procRow
                                required property var modelData

                                Layout.fillWidth: true
                                spacing: 6

                                LunarIcon {
                                    size: 13
                                    icon: "apps"
                                    color: Qt.alpha(Theme.surfaceForeground, 0.6)
                                }

                                Text {
                                    text: procRow.modelData.name || ""
                                    color: Theme.surfaceForeground
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                    font.family: Fonts.robotoFlexFamily
                                    renderType: Text.NativeRendering
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: `${procRow.modelData.cpu}% CPU`
                                    color: procRow.modelData.cpu > 50 ? Theme.tertiary : Qt.alpha(Theme.surfaceForeground, 0.75)
                                    font.pixelSize: 10
                                    font.family: Fonts.robotoFlexFamily
                                    renderType: Text.NativeRendering
                                }

                                Text {
                                    text: `${procRow.modelData.mem}% RAM`
                                    color: Qt.alpha(Theme.surfaceForeground, 0.55)
                                    font.pixelSize: 10
                                    font.family: Fonts.robotoFlexFamily
                                    renderType: Text.NativeRendering
                                }
                            }
                        }
                    }
                }

                // ─── 5. Action Button (Open btop) ────────────────────────────
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    radius: Variables.radiusSm
                    color: btopBtnHover.hovered
                        ? Qt.alpha(Theme.primary, 0.22)
                        : Qt.alpha(Theme.surfaceContainerHigh, 0.75)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineVariant, btopBtnHover.hovered ? 0.6 : 0.3)

                    Behavior on color { ColorAnimation { duration: 150 } }

                    HoverHandler { id: btopBtnHover }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            SystemMonitorState.launchTaskManager()
                            root.close()
                        }
                    }

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        LunarIcon {
                            size: 14
                            icon: "speed"
                            color: btopBtnHover.hovered ? Theme.primary : Theme.surfaceForeground
                        }

                        Text {
                            text: "Open Activity Monitor (btop)"
                            color: btopBtnHover.hovered ? Theme.primary : Theme.surfaceForeground
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            font.family: Fonts.robotoFlexFamily
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }
        }
    }
}
