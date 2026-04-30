pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

import "../../../components/nav"
import "../../../components/shapes"
import "../../../core"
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
        "circle",
        "slanted",
        "arch",
        "pill",
        "ghostish",
        "fan",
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

    readonly property string currentSchemeLabel: {
        for (let index = 0; index < root.schemeItems.length; index++) {
            if (root.schemeItems[index].id === root.currentScheme)
                return root.schemeItems[index].label
        }

        return "Auto"
    }

    property real horizontalPadding: 10
    property real verticalPadding: 7

    implicitWidth: stripRow.implicitWidth + (root.horizontalPadding * 2)
    implicitHeight: stripRow.implicitHeight + (root.verticalPadding * 2)

    function syncFromText(fileContent) {
        if (!fileContent || fileContent.trim().length === 0)
            return

        try {
            const payload = JSON.parse(fileContent)
            root.currentScheme = payload.scheme || "scheme-tonal-spot"
            root.currentMode = payload.mode || "dark"
            root.currentWallpaper = payload.wallpaper || ""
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

    function swatchWidth(shapeKey) {
        switch (shapeKey) {
        case "pill":
            return 40
        case "arrow":
            return 36
        case "slanted":
        case "fan":
            return 34
        default:
            return 28
        }
    }

    function swatchHeight(shapeKey) {
        switch (shapeKey) {
        case "pill":
            return 18
        default:
            return 24
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Theme.surfaceContainer, 0.92)
        border.width: 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.18)
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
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
            color: Qt.alpha(Theme.surfaceContainerHighest, 0.94)
            border.width: 1
            border.color: Qt.alpha(Theme.outlineSoft, 0.18)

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
                    iconName: "go-next"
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

        Row {
            spacing: 7

            Repeater {
                model: root.previewShapes.length

                delegate: Item {
                    required property int index

                    width: root.swatchWidth(root.previewShapes[index])
                    height: root.swatchHeight(root.previewShapes[index])

                    MaterialShape {
                        anchors.fill: parent
                        insetRatio: 0.02
                        preserveAspectRatio: true
                        shapeKey: root.previewShapes[index]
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
            radius: 18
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
                    radius: 14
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

    FileView {
        id: activeSchemeFile
        path: `${Paths.stateRoot}/lunar/active-scheme.json`
        watchChanges: true

        onFileChanged: activeSchemeFile.reload()
        onLoaded: root.syncFromText(activeSchemeFile.text())
        onTextChanged: if (activeSchemeFile.loaded) root.syncFromText(activeSchemeFile.text())
    }
}
