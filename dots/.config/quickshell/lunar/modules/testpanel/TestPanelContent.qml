pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../../components"
import "../../core"
import "../../theme"

Item {
    id: root

    readonly property var barOptions: ConfigStore.options.bar
    readonly property var clockOptions: ConfigStore.options.clock
    readonly property var uiOptions: ConfigStore.options.ui
    readonly property var workspaceOptions: ConfigStore.options.bar.workspaces
    readonly property bool verticalBarMode: root.barOptions.position === "left" || root.barOptions.position === "right"
    readonly property var availableBarShapes: root.verticalBarMode
        ? ["clamshell", "arch", "fan", "pill"]
        : ["slanted", "clamshell", "arch", "fan", "pill"]
    readonly property var availableWorkspaceShapes: ConfigStore.materialShapeKeys
    readonly property string selectedBarShape: {
        if (root.verticalBarMode && root.barOptions.shape === "slanted")
            return "clamshell"
        return root.barOptions.shape || "slanted"
    }

    implicitWidth: 360
    implicitHeight: frame.implicitHeight

    SurfaceFrame {
        id: frame
        anchors.fill: parent
        padding: 10
        frameRadius: Variables.radiusPanelLarge
        surfaceOpacity: 0.96

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Lunar Test Panel"
                        color: Theme.backgroundForeground
                        font.pixelSize: 15
                        font.bold: true
                    }

                    Text {
                        text: "~/.config/lunar/config.json"
                        color: Theme.surfaceForeground
                        opacity: 0.72
                        font.pixelSize: 11
                    }
                }

                Button {
                    text: "Close"
                    onClicked: TestPanelState.close()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.outlineSoft
                opacity: 0.8
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 14
                rowSpacing: 10

                Text {
                    text: "Bar position"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarComboBox {
                    Layout.fillWidth: true
                    model: ["top", "bottom", "left", "right"]
                    currentIndex: model.indexOf(root.barOptions.position)
                    onActivated: index => ConfigStore.setBarPosition(model[index])
                }

                Text {
                    text: "Bar shape"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarComboBox {
                    Layout.fillWidth: true
                    model: root.availableBarShapes
                    currentIndex: model.indexOf(root.selectedBarShape)
                    onActivated: index => ConfigStore.setBarShape(model[index])
                }

                Text {
                    text: "Horizontal margin"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarSpinBox {
                    Layout.fillWidth: true
                    from: 0
                    to: 64
                    value: root.barOptions.horizontalMargin
                    editable: true
                    onValueModified: ConfigStore.setBarHorizontalMargin(value)
                }

                Text {
                    text: "Vertical margin"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarSpinBox {
                    Layout.fillWidth: true
                    from: 0
                    to: 64
                    value: root.barOptions.verticalMargin
                    editable: true
                    onValueModified: ConfigStore.setBarVerticalMargin(value)
                }

                Text {
                    text: "Bar opacity"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarSpinBox {
                    Layout.fillWidth: true
                    from: 35
                    to: 100
                    value: root.barOptions.opacity ?? 72
                    editable: true
                    onValueModified: ConfigStore.setBarOpacity(value)
                }

                Text {
                    text: "Workspaces shown"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarSpinBox {
                    Layout.fillWidth: true
                    from: 1
                    to: 16
                    value: root.workspaceOptions.shown ?? 8
                    editable: true
                    onValueModified: ConfigStore.setWorkspaceCount(value)
                }

                Text {
                    text: "Empty shape"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarComboBox {
                    Layout.fillWidth: true
                    model: root.availableWorkspaceShapes
                    currentIndex: model.indexOf(root.workspaceOptions.emptyShape || "arch")
                    onActivated: index => ConfigStore.setWorkspaceEmptyShape(model[index])
                }

                Text {
                    text: "Occupied shape"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarComboBox {
                    Layout.fillWidth: true
                    model: root.availableWorkspaceShapes
                    currentIndex: model.indexOf(root.workspaceOptions.occupiedShape || "fan")
                    onActivated: index => ConfigStore.setWorkspaceOccupiedShape(model[index])
                }

                Text {
                    text: "Active shape"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarComboBox {
                    Layout.fillWidth: true
                    model: root.availableWorkspaceShapes
                    currentIndex: model.indexOf(root.workspaceOptions.activeShape || "pixelcircle")
                    onActivated: index => ConfigStore.setWorkspaceActiveShape(model[index])
                }

                Text {
                    text: "Number reveal delay"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                }

                LunarSpinBox {
                    Layout.fillWidth: true
                    from: 0
                    to: 400
                    value: root.workspaceOptions.numberRevealDelay ?? 90
                    editable: true
                    onValueModified: ConfigStore.setWorkspaceNumberRevealDelay(value)
                }

            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.outlineSoft
                opacity: 0.8
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 20

                LunarToggle {
                    text: "Translucent bar"
                    checked: root.barOptions.translucent
                    onToggled: ConfigStore.setBarTranslucent(checked)
                }

                LunarToggle {
                    text: "24-hour clock"
                    checked: root.clockOptions.use24Hour
                    onToggled: ConfigStore.setClockUse24Hour(checked)
                }

                LunarToggle {
                    text: "Show seconds"
                    checked: root.clockOptions.showSeconds
                    onToggled: ConfigStore.setClockShowSeconds(checked)
                }

                LunarToggle {
                    text: "Toggle icons"
                    checked: root.uiOptions.toggleIcons
                    onToggled: ConfigStore.setToggleIconsEnabled(checked)
                }
            }
        }
    }
}
