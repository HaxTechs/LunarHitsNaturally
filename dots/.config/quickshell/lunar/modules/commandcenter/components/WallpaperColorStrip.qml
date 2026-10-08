pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

import "../../../components/nav"
import "../../../components/shapes"
import "../../.."
import "../../../theme"

Item {
    id: root

    readonly property var schemeItems: [
        { id: "scheme-tonal-spot", label: "Auto" },
        { id: "scheme-vibrant", label: "Vibrant" },
        { id: "scheme-expressive", label: "Expressive" },
        { id: "scheme-rainbow", label: "Rainbow" },
        { id: "scheme-fruit-salad", label: "Fruit" },
        { id: "scheme-monochrome", label: "Monochrome" },
        { id: "scheme-neutral", label: "Neutral" },
        { id: "scheme-content", label: "Content" },
        { id: "scheme-fidelity", label: "Fidelity" }
    ]
    readonly property var previewShapes: [
        "pill",
        "ghostish",        
        "fan",
        "slanted",
        "arrow"
    ]
    readonly property var previewColors: [
        Theme.primary,
        Theme.secondary,
        Theme.tertiary,
        Theme.primaryContainer,
        Theme.secondaryContainer,
        Theme.tertiaryContainer,
        Theme.surfaceBright
    ]

    property string currentScheme: "scheme-tonal-spot"
    property string currentMode: "dark"
    property string currentWallpaper: ""
    property string customColor: ""
    property bool picking: false

    readonly property string currentSchemeLabel: {
        for (let index = 0; index < root.schemeItems.length; index++) {
            if (root.schemeItems[index].id === root.currentScheme)
                return root.schemeItems[index].label
        }
        return "Auto"
    }

    readonly property real swatchSize: 26

    property real horizontalPadding: 10
    property real verticalPadding: 7

    implicitWidth: mainRow.implicitWidth
    implicitHeight: mainRow.implicitHeight

    function syncFromText(fileContent) {
        if (!fileContent || fileContent.trim().length === 0)
            return

        try {
            const payload = JSON.parse(fileContent)
            root.currentScheme = payload.scheme || "scheme-tonal-spot"
            root.currentMode = payload.mode || "dark"
            root.currentWallpaper = payload.wallpaper || ""
            root.customColor = payload.custom_color || ""
        } catch (error) {
            console.warn("WallpaperColorStrip: failed to parse active scheme:", error)
        }
    }

    function selectScheme(schemeId) {
        if (!schemeId)
            return

        popup.close()
        if (schemeId === root.currentScheme)
            return

        root.currentScheme = schemeId
        Quickshell.execDetached([
            `${Paths.configRoot}/hypr/hyprland/scripts/wallpaper.sh`,
            "scheme",
            schemeId
        ])
    }

    function pickColor() {
        if (root.picking)
            return

        root.picking = true
        pickerProcess.running = true
    }

    function resetToWallpaper() {
        Quickshell.execDetached([
            `${Paths.configRoot}/hypr/hyprland/scripts/wallpaper.sh`,
            "reset-theme"
        ])
    }

    function contrastForeground(c) {
        if (!c || c === "") return Theme.backgroundForeground
        try {
            const qc = Qt.color(c)
            const lum = (0.299 * qc.r) + (0.587 * qc.g) + (0.114 * qc.b)
            return lum > 0.55 ? "#11161d" : "#ffffff"
        } catch (_) {
            return Theme.backgroundForeground
        }
    }

    Row {
        id: mainRow
        anchors.centerIn: parent
        spacing: 8

        // Main color strip capsule
        Rectangle {
            id: stripCapsule
            implicitWidth: stripRow.implicitWidth + (root.horizontalPadding * 2)
            implicitHeight: stripRow.implicitHeight + (root.verticalPadding * 2)
            width: implicitWidth
            height: implicitHeight
            radius: height / 3
            color: Theme.surfaceContainer
            border.width: 1
            border.color: Qt.alpha(Theme.outlineSoft, 0.18)

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: "transparent"
                border.width: 1
                border.color: Qt.alpha(Theme.primaryContainerForeground, 0.04)
            }

            Row {
                id: stripRow
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    id: schemeButton
                    width: schemeRow.implicitWidth + 18
                    height: 34
                    radius: height / 2
                    color: Qt.alpha(Theme.primarySoft, 0.94)

                    Row {
                        id: schemeRow
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: root.currentSchemeLabel
                            color: Theme.backgroundForeground
                            font.pixelSize: 13
                            font.bold: true
                            renderType: Text.NativeRendering
                        }

                        ShellIcon {
                            iconName: "chevron_right"
                            iconColor: Qt.alpha(Theme.surfaceVariantForeground, 0.9)
                            implicitSize: 16
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.visible ? popup.close() : popup.open()
                    }
                }

                // Swatch row — all shapes in identical square containers, evenly spaced
                Row {
                    spacing: 5
                    anchors.verticalCenter: parent.verticalCenter

                    Repeater {
                        model: root.previewShapes.length

                        delegate: Item {
                            required property int index

                            width:  root.swatchSize
                            height: root.swatchSize
                            anchors.verticalCenter: parent.verticalCenter

                            MaterialShape {
                                anchors.fill: parent
                                insetRatio:          0.02
                                preserveAspectRatio: false
                                shapeKey:  root.previewShapes[index]
                                fillColor: root.previewColors[index % root.previewColors.length]
                            }
                        }
                    }
                }
            }

            Popup {
                id: popup
                y: -(height + 8)
                x: schemeButton.x
                width: 178
                padding: 6
                modal: false
                focus: true
                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
                background: Rectangle {
                    radius: Variables.radiusXxl
                    color: Qt.alpha(Theme.surfaceContainerHigh, 0.98)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineSoft, 0.22)
                }

                contentItem: Column {
                    spacing: 3

                    Repeater {
                        model: root.schemeItems

                        delegate: Rectangle {
                            required property var modelData
                            width: popup.width - (popup.padding * 2)
                            height: 34
                            radius: Variables.radiusLg
                            color: root.currentScheme === modelData.id
                                ? Qt.alpha(Theme.primaryContainer, 0.78)
                                : mouseArea.containsMouse
                                    ? Qt.alpha(Theme.surfaceBright, 0.58)
                                    : "transparent"

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                text: modelData.label
                                color: root.currentScheme === modelData.id
                                    ? Theme.primaryContainerForeground
                                    : Theme.backgroundForeground
                                font.pixelSize: 13
                                font.bold: root.currentScheme === modelData.id
                                renderType: Text.NativeRendering
                            }

                            MouseArea {
                                id: mouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selectScheme(parent.modelData.id)
                            }
                        }
                    }
                }
            }
        }

        // Standalone Eyedropper button outside the color strip:
        // Round by default, square when activated with custom color
        Rectangle {
            id: pickerButton
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40

            readonly property bool isActivated: root.customColor.length > 0 || root.picking

            radius: isActivated ? Variables.radiusSm : (height / 2)
            Behavior on radius {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }

            color: root.picking
                ? Qt.alpha(Theme.tertiary, 0.94)
                : pickerArea.containsMouse
                    ? (root.customColor.length > 0 ? Qt.lighter(root.customColor, 1.15) : Theme.surfaceBright)
                    : root.customColor.length > 0
                        ? Qt.alpha(root.customColor, 0.92)
                        : Qt.alpha(Theme.surfaceContainerHighest, 0.96)

            Behavior on color {
                ColorAnimation { duration: 180 }
            }

            border.width: root.customColor.length > 0 ? 1.5 : 1
            border.color: root.customColor.length > 0
                ? Qt.lighter(root.customColor, 1.25)
                : Qt.alpha(Theme.outlineSoft, 0.35)

            Behavior on border.color {
                ColorAnimation { duration: 180 }
            }

            ShellIcon {
                anchors.centerIn: parent
                iconName: "colorize"
                iconColor: root.picking
                    ? root.contrastForeground(Theme.tertiary)
                    : root.customColor.length > 0
                        ? root.contrastForeground(root.customColor)
                        : Theme.backgroundForeground
                implicitSize: 24
            }

            MouseArea {
                id: pickerArea
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        root.resetToWallpaper()
                    } else {
                        root.pickColor()
                    }
                }
            }
        }
    }

    Process {
        id: pickerProcess

        command: [`${Paths.configRoot}/hypr/hyprland/scripts/wallpaper.sh`, "pick-color"]
        onExited: {
            root.picking = false
            activeSchemeFile.reload()
        }
    }

    FileView {
        id: activeSchemeFile
        path: `${Paths.stateRoot}/lunar/active-scheme.json`
        watchChanges: true

        onFileChanged: activeSchemeFile.reload()
        onLoaded: root.syncFromText(activeSchemeFile.text())
        onTextChanged: if (activeSchemeFile.loaded) root.syncFromText(activeSchemeFile.text())
    }
}
