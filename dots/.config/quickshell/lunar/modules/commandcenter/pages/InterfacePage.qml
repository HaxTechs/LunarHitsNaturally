pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../../../components"
import "../../../components/nav"
import "../../.."
import "../../../theme"
import "../components"

Flickable {
    id: root

    property string searchQuery: ""
    property color accentColor: Theme.secondary

    readonly property string normalizedQuery: root.searchQuery.trim().toLowerCase()

    function matchesLabels(labels) {
        if (!root.normalizedQuery)
            return true

        for (let i = 0; i < labels.length; i++) {
            if ((labels[i] || "").toLowerCase().includes(root.normalizedQuery))
                return true
        }

        return false
    }

    function groupVisible(labels) {
        return root.matchesLabels(labels)
    }

    clip: true
    contentWidth: width
    contentHeight: Math.max(contentColumn.implicitHeight + Variables.ccPageTitleTop, height)
    boundsBehavior: Flickable.OvershootBounds
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

    ColumnLayout {
        id: contentColumn
        width: parent.width
        y: Variables.ccPageTitleTop
        spacing: Variables.spaceLg

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "Interface"
            color: Qt.alpha(root.accentColor, 0.92)
            font.pixelSize: 34
            font.weight: Font.DemiBold
            style: Text.Outline
            styleColor: Qt.alpha(root.accentColor, 0.08)
            renderType: Text.NativeRendering
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Variables.ccPageTitleBottomGap
        }

        // ─── Group 1: Window Tiling Layout ────────────────────────────────────
        SettingsGroup {
            visible: root.groupVisible(["window layout", "layout", "tiling", "dwindle", "master", "scrolling", "monocle", "columns", "grid"])
            title: "Window Tiling Layout"
            subtitle: "Select the active tiling engine for Hyprland workspaces."

            // Grid of Layout Cards (3x2 Architecture)
            GridLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                columns: width > 420 ? 3 : 2
                columnSpacing: 10
                rowSpacing: 10

                Repeater {
                    model: HyprlandLayoutState.availableLayouts

                    delegate: LayoutCard {
                        id: cardDelegate
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        layoutData: cardDelegate.modelData
                        cardIndex: cardDelegate.index + 1
                        selected: HyprlandLayoutState.currentLayout === cardDelegate.modelData.id
                        onActivated: HyprlandLayoutState.setLayout(cardDelegate.modelData.id)
                    }
                }
            }

            // Quick Actions Bar
            Item {
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                Layout.preferredHeight: 36

                RowLayout {
                    anchors.fill: parent
                    spacing: 12

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        implicitHeight: 32
                        implicitWidth: shortcutRow.implicitWidth + 20
                        radius: 16
                        color: Qt.alpha(Theme.surfaceContainerHighest, 0.45)

                        RowLayout {
                            id: shortcutRow
                            anchors.centerIn: parent
                            spacing: 6

                            ShellIcon {
                                iconName: "keyboard"
                                implicitSize: 16
                                iconColor: Qt.alpha(Theme.backgroundForeground, 0.6)
                            }

                            Text {
                                text: "Hotkey: Super + Alt + L"
                                color: Qt.alpha(Theme.backgroundForeground, 0.75)
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                        }
                    }
                }
            }
        }

        // ─── Group 2: Window & Layer Motion ───────────────────────────────────
        SettingsGroup {
            visible: root.groupVisible(["animation", "animations", "motion", "silk", "expressive", "bloom", "hyper", "diablo", "spring", "bezier"])
            title: "Motion & Animation Engine"
            subtitle: "Physics-based curves and timing for window launches, popups, and layer surfaces."

            // Grid of Animation Cards (3 on top row, 2 centered on bottom row)
            ColumnLayout {
                id: animGridColumn
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                spacing: 10

                readonly property real cardWidth: Math.floor((width - 20) / 3)

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Repeater {
                        model: HyprlandAnimationState.availablePresets.slice(0, 3)

                        delegate: AnimationCard {
                            id: topAnimDelegate
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true
                            presetData: topAnimDelegate.modelData
                            cardIndex: topAnimDelegate.index + 1
                            selected: HyprlandAnimationState.currentPreset === topAnimDelegate.modelData.id
                            onActivated: HyprlandAnimationState.setPreset(topAnimDelegate.modelData.id)
                        }
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10

                    Repeater {
                        model: HyprlandAnimationState.availablePresets.slice(3, 5)

                        delegate: AnimationCard {
                            id: bottomAnimDelegate
                            required property var modelData
                            required property int index
                            Layout.preferredWidth: animGridColumn.cardWidth
                            presetData: bottomAnimDelegate.modelData
                            cardIndex: bottomAnimDelegate.index + 4
                            selected: HyprlandAnimationState.currentPreset === bottomAnimDelegate.modelData.id
                            onActivated: HyprlandAnimationState.setPreset(bottomAnimDelegate.modelData.id)
                        }
                    }
                }
            }

            // Quick Actions Bar
            Item {
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                Layout.preferredHeight: 36

                RowLayout {
                    anchors.fill: parent
                    spacing: 12

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        implicitHeight: 32
                        implicitWidth: animShortcutRow.implicitWidth + 20
                        radius: 16
                        color: Qt.alpha(Theme.surfaceContainerHighest, 0.45)

                        RowLayout {
                            id: animShortcutRow
                            anchors.centerIn: parent
                            spacing: 6

                            ShellIcon {
                                iconName: "keyboard"
                                implicitSize: 16
                                iconColor: Qt.alpha(Theme.backgroundForeground, 0.6)
                            }

                            Text {
                                text: "Hotkey: Super + Shift + A"
                                color: Qt.alpha(Theme.backgroundForeground, 0.75)
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                        }
                    }
                }
            }
        }

        // ─── Group 3: Engine Tuning ───────────────────────────────────────────
        SettingsGroup {
            visible: root.groupVisible(["tuning", "engine", "mfact", "orientation", "columns", "smart split", "preserve split"])
            title: "Layout Engine Tuning"
            subtitle: `Active engine options for ${HyprlandLayoutState.currentLayoutInfo.name}.`

            // Master Settings
            SettingsRow {
                visible: HyprlandLayoutState.currentLayout === "master" && root.matchesLabels(["orientation", "master"])
                label: "Master orientation"

                LunarComboBox {
                    Layout.preferredWidth: 156
                    model: ["left", "right", "top", "bottom", "center"]
                    currentIndex: Math.max(0, model.indexOf(HyprlandLayoutState.masterOrientation))
                    onActivated: index => HyprlandLayoutState.setMasterOrientation(model[index])
                }
            }

            SettingsRow {
                visible: HyprlandLayoutState.currentLayout === "master" && root.matchesLabels(["master split", "mfact", "ratio"])
                label: "Master split ratio (%)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 20
                    to: 80
                    value: HyprlandLayoutState.masterFactor
                    onValueModified: HyprlandLayoutState.setMasterFactor(value)
                }
            }

            // Scrolling Settings
            SettingsRow {
                visible: HyprlandLayoutState.currentLayout === "scrolling" && root.matchesLabels(["column width", "scrolling"])
                label: "Column width (%)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 25
                    to: 100
                    value: HyprlandLayoutState.scrollingColumnWidth
                    onValueModified: HyprlandLayoutState.setScrollingColumnWidth(value)
                }
            }

            // Dwindle Settings
            SettingsRow {
                visible: HyprlandLayoutState.currentLayout === "dwindle" && root.matchesLabels(["preserve split", "dwindle"])
                label: "Preserve split"

                LunarToggle {
                    checked: HyprlandLayoutState.dwindlePreserveSplit
                    onToggled: HyprlandLayoutState.setDwindlePreserveSplit(checked)
                }
            }

            SettingsRow {
                visible: HyprlandLayoutState.currentLayout === "dwindle" && root.matchesLabels(["smart split", "dwindle"])
                label: "Smart split"

                LunarToggle {
                    checked: HyprlandLayoutState.dwindleSmartSplit
                    onToggled: HyprlandLayoutState.setDwindleSmartSplit(checked)
                }
            }

            // Lua Custom Layout Info
            SettingsRow {
                visible: HyprlandLayoutState.currentLayout.startsWith("lua:")
                label: "Lua Layout Engine"

                Rectangle {
                    Layout.preferredWidth: 130
                    Layout.preferredHeight: 30
                    radius: 15
                    color: Qt.alpha(Theme.secondary, 0.18)
                    border.width: 1
                    border.color: Qt.alpha(Theme.secondary, 0.4)

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        ShellIcon {
                            iconName: "check_circle"
                            implicitSize: 15
                            iconColor: Theme.secondary
                        }

                        Text {
                            text: "Lua Native"
                            color: Theme.secondary
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            // Monocle Info
            SettingsRow {
                visible: HyprlandLayoutState.currentLayout === "monocle"
                label: "Monocle Deck Mode"

                Rectangle {
                    Layout.preferredWidth: 130
                    Layout.preferredHeight: 30
                    radius: 15
                    color: Qt.alpha(Theme.primary, 0.18)
                    border.width: 1
                    border.color: Qt.alpha(Theme.primary, 0.4)

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        ShellIcon {
                            iconName: "fullscreen"
                            implicitSize: 15
                            iconColor: Theme.primary
                        }

                        Text {
                            text: "Deck Active"
                            color: Theme.primary
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
        }

        // ─── Group 4: Window Spacing & Snapping ────────────────────────────────
        SettingsGroup {
            visible: root.groupVisible(["snapping", "gaps", "border", "resize"])
            title: "Window Spacing & Snapping"
            subtitle: "Workspace margins, snapping behavior, and borders."

            SettingsRow {
                visible: root.matchesLabels(["inner gaps", "gaps"])
                label: "Inner window gaps (px)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 0
                    to: 32
                    value: 4
                    onValueModified: HyprlandLayoutState.runEval(`hl.config({ general = { gaps_in = ${value} } })`)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["outer gaps", "gaps"])
                label: "Outer window gaps (px)"

                LunarSpinBox {
                    Layout.preferredWidth: 156
                    from: 0
                    to: 48
                    value: 5
                    onValueModified: HyprlandLayoutState.runEval(`hl.config({ general = { gaps_out = ${value} } })`)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["resize on border", "border"])
                label: "Resize on border"

                LunarToggle {
                    checked: true
                    onToggled: HyprlandLayoutState.runEval(`hl.config({ general = { resize_on_border = ${checked ? "true" : "false"} } })`)
                }
            }

            SettingsRow {
                visible: root.matchesLabels(["snap", "window snap"])
                label: "Window edge snapping"

                LunarToggle {
                    checked: true
                    onToggled: HyprlandLayoutState.runEval(`hl.config({ general = { snap = { enabled = ${checked ? "true" : "false"} } } })`)
                }
            }
        }

        // ─── Group 5: Hardware Display Brightness ─────────────────────────────
        SettingsGroup {
            visible: root.groupVisible(["brightness", "display", "monitor", "screen", "hardware", "ddc", "backlight"])
            title: "Hardware Display Brightness"
            subtitle: "Physical hardware backlight control via DDC/CI and kernel backlight."

            SettingsRow {
                label: "Synchronize all displays"

                LunarToggle {
                    checked: BrightnessState.syncAllMonitors
                    onToggled: BrightnessState.syncAllMonitors = checked
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 12
                rowSpacing: 12

                Repeater {
                    model: BrightnessState.monitors

                    delegate: ColumnLayout {
                        id: monCol
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 6

                        readonly property string shortModel: {
                            const raw = String(monCol.modelData.model || "").trim()
                            if (!raw)
                                return monCol.modelData.name || "Display"
                            const parts = raw.split(":")
                            if (parts.length >= 2 && parts[1].trim().length > 0)
                                return parts[1].trim()
                            return raw
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            ShellIcon {
                                iconName: "desktop_windows"
                                implicitSize: 16
                                iconColor: Theme.primary
                            }

                            Text {
                                Layout.fillWidth: true
                                text: monCol.shortModel
                                color: Theme.backgroundForeground
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                implicitHeight: 20
                                implicitWidth: portText.implicitWidth + 10
                                radius: 10
                                color: Qt.alpha(Theme.surfaceContainerHighest, 0.6)

                                Text {
                                    id: portText
                                    anchors.centerIn: parent
                                    text: monCol.modelData.name
                                    color: Qt.alpha(Theme.backgroundForeground, 0.7)
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                }
                            }
                        }

                        LunarSlider {
                            Layout.fillWidth: true
                            trackHeight: 38
                            from: 0.01
                            to: 1.0
                            value: (monCol.modelData.brightness || 50) / 100.0
                            iconName: "brightness_medium"
                            onValueModified: val => BrightnessState.setMonitorBrightness(monCol.modelData.name, val)
                        }
                    }
                }
            }
        }

        // Bottom spacing for floating navigation and search clearance
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Variables.ccPageFooterSpace + 100
        }
    }
}
