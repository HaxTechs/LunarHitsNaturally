pragma ComponentBehavior: Bound

import QtQuick
import "../../"
import "../../components"
import "../../components/visualizer"
import "../../theme"
import "."
import "sections"

Item {
    id: root

    required property string shapeKey
    required property real surfaceOpacity
    required property var screenModel
    property bool verticalMode: false
    readonly property string effectiveShapeKey: (root.verticalMode && root.shapeKey === "slanted")
        ? "clamshell"
        : root.shapeKey

    readonly property real contentLeftPadding: {
        switch (root.effectiveShapeKey) {
        case "clamshell":
            return root.verticalMode ? 10 : 28
        case "fan":
            return 30
        case "arch":
            return 22
        case "pill":
            return 20
        default:
            return 22
        }
    }

    readonly property real contentRightPadding: {
        switch (root.effectiveShapeKey) {
        case "clamshell":
            return root.verticalMode ? 10 : 28
        case "fan":
            return 34
        case "arch":
            return 22
        case "pill":
            return 20
        default:
            return 22
        }
    }

    implicitWidth: root.verticalMode ? BarMetrics.sideThickness : shell.implicitWidth
    implicitHeight: shell.implicitHeight

    readonly property bool trayExpanded: !root.verticalMode && systemTraySection.expanded
    readonly property bool trayPopupOpen: !root.verticalMode && systemTraySection.popupActive
    readonly property real trayPopupLocalX: shell.contentLeftPadding + systemTraySection.x + systemTraySection.popupX - 16
    readonly property real trayPopupWidth: systemTraySection.popupWidth + 32
    readonly property real trayPopupHeight: root.height + systemTraySection.popupHeight + 36

    readonly property bool workspacePeekOpen: !root.verticalMode && workspaceSection.peekExpanded
    readonly property bool workspacePeekKeyboardActive: !root.verticalMode && workspaceSection.keyboardPeekMode
    readonly property real workspacePeekLocalX: shell.contentLeftPadding + workspaceSection.x + workspaceSection.peekLocalX
    readonly property real workspacePeekWidth: workspaceSection.peekMaskWidth
    readonly property real workspacePeekHeight: workspaceSection.peekMaskHeight
    readonly property bool powerMenuOpen: !root.verticalMode && quickSettingsSection.expanded && quickSettingsSection.powerMenuOpen

    BarShapeSurface {
        id: shell
        anchors.fill: parent
        shapeKey: root.effectiveShapeKey
        verticalMode: root.verticalMode
        fillColor: Theme.surface
        borderColor: Qt.alpha(Theme.primary, 0.58)
        borderWidth: 1
        surfaceOpacity: root.surfaceOpacity
        contentLeftPadding: root.verticalMode ? 10 : root.contentLeftPadding
        contentRightPadding: root.verticalMode ? 10 : root.contentRightPadding
        contentTopPadding: root.verticalMode ? 18 : 8
        contentBottomPadding: root.verticalMode ? 18 : 8
        backdropActive: !root.verticalMode && (ConfigStore.options.visualizer.barEnabled ?? true)
        backdropComponent: Component {
            VisualizerSurface {
                styleKey: ConfigStore.options.visualizer.barStyle || "catmull_rom"
                primaryColor: Theme.primary
                secondaryColor: Theme.tertiary
                opacityScale: Math.max(0.05, Math.min(0.80, Number(ConfigStore.options.visualizer.barOpacity ?? 22) / 100.0))
                active: !root.verticalMode && (ConfigStore.options.visualizer.barEnabled ?? true)
            }
        }

        Item {
            id: horizontalBarContent
            anchors.fill: parent
            visible: !root.verticalMode

            ActiveAppSection {
                id: activeAppSection
                anchors.left: parent.left
                anchors.leftMargin: 0
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(Math.min(parent.width < 1400 ? 165 : 260, Math.max(120, parent.width * 0.22)), implicitWidth)
                screenModel: root.screenModel

                Behavior on width {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }

            QuickNoteSection {
                id: quickNoteSection
                anchorX: activeAppSection.x + activeAppSection.width + Variables.spaceSm

                Behavior on anchorX {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }

            CpuRamSection {
                id: cpuRamSection
                screenModel: root.screenModel
                anchorX: quickNoteSection.anchorX + quickNoteSection.collapsedWidth + Variables.spaceSm

                Behavior on anchorX {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }

            NotificationSection {
                id: notificationSection
                screenModel: root.screenModel
                anchorX: workspaceSection.x - Variables.spaceSm

                Behavior on anchorX {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }

            WorkspaceSection {
                id: workspaceSection
                anchors.centerIn: parent
                screenModel: root.screenModel
                verticalMode: false
            }

            SystemTraySection {
                id: systemTraySection
                screenModel: root.screenModel
                anchorX: workspaceSection.x + workspaceSection.width + Variables.spaceSm
                maxAvailableWidth: Math.max(88, (mediaSection.visible ? (mediaSection.anchorX - mediaSection.collapsedWidth - Variables.spaceSm) : (quickSettingsSection.anchorX - quickSettingsSection.collapsedWidth)) - (workspaceSection.x + workspaceSection.width + (Variables.spaceSm * 2)))

                Behavior on anchorX {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }

            MediaSection {
                id: mediaSection
                screenModel: root.screenModel
                anchorX: quickSettingsSection.anchorX - quickSettingsSection.collapsedWidth - Variables.spaceSm
                maxAvailableWidth: Math.max(46, Math.min(340, (quickSettingsSection.anchorX - quickSettingsSection.collapsedWidth - Variables.spaceSm) - (workspaceSection.x + workspaceSection.width + (systemTraySection.expanded ? systemTraySection.width : 36) + (Variables.spaceSm * 3))))

                Behavior on anchorX {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }

            ClockSection {
                id: clockSection
            }

            QuickSettingsSection {
                id: quickSettingsSection
                screenModel: root.screenModel
                anchorX: clockSection.x - Variables.spaceSm

                Behavior on anchorX {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        Item {
            id: verticalBarContent
            anchors.fill: parent
            visible: root.verticalMode

            WorkspaceSection {
                anchors.centerIn: parent
                screenModel: root.screenModel
                verticalMode: true
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 0
                implicitWidth: rotatedClock.implicitWidth
                implicitHeight: rotatedClock.implicitHeight

                Item {
                    id: rotatedClock
                    anchors.centerIn: parent
                    implicitWidth: clockChip.implicitHeight
                    implicitHeight: clockChip.implicitWidth

                    ClockSection {
                        id: clockChip
                        anchors.centerIn: parent
                        rotation: -90
                        transformOrigin: Item.Center
                    }
                }
            }
        }
    }
}
