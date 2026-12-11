pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../.."
import "../../components"
import "../../theme"

PanelWindow {
    id: root

    required property var screenModel
    screen: screenModel

    readonly property string screenMonitorName: Hyprland.monitorFor(screenModel)?.name || (screenModel?.name ?? "")
    readonly property bool isFocusedScreen: ScreenshotState.targetMonitorName !== ""
        ? root.screenMonitorName === ScreenshotState.targetMonitorName
        : (Hyprland.focusedMonitor?.name === root.screenMonitorName || !Hyprland.focusedMonitor)

    readonly property bool shouldShow: ScreenshotState.active && root.isFocusedScreen

    visible: root.shouldShow || cardWrapper.opacity > 0.005
    color: "transparent"
    exclusiveZone: 0

    WlrLayershell.namespace: "quickshell:screenshot-pill"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        bottom: true
    }

    margins {
        bottom: 32
    }

    implicitWidth: ScreenshotState.shotType === "ocr" ? 380 : 504
    implicitHeight: 72

    mask: Region {
        item: root.shouldShow ? pillSurface : null
    }

    Item {
        id: cardWrapper
        anchors.fill: parent

        property real yOffset: root.shouldShow ? 0 : 26
        opacity: root.shouldShow ? 1 : 0
        scale: root.shouldShow ? 1 : 0.88

        transform: Translate {
            y: cardWrapper.yOffset
        }

        Behavior on opacity {
            NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: 280; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }
        Behavior on yOffset {
            NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
        }

        // Main Glassy Card Surface
        Rectangle {
            id: pillSurface
            anchors.fill: parent
            radius: Variables.radiusPanel
            color: Qt.alpha(Theme.surfaceContainerHighest, 0.94)
            border.width: 1
            border.color: Qt.alpha(Theme.outlineVariant, 0.35)

            // Pause auto-dismiss countdown on mouse hover
            HoverHandler {
                id: pillHover
                onHoveredChanged: {
                    if (hovered) {
                        ScreenshotState.pauseTimer()
                    } else {
                        ScreenshotState.resumeTimer()
                    }
                }
            }

            // Main Content Row
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 12
                anchors.topMargin: 8
                anchors.bottomMargin: 8
                spacing: 12

                // ─── Thumbnail Preview ──────────────────────────────────────
                Rectangle {
                    id: thumbBox
                    Layout.preferredWidth: 62
                    Layout.preferredHeight: 52
                    Layout.alignment: Qt.AlignVCenter
                    radius: Variables.radiusMd
                    color: Theme.surfaceContainerLowest
                    clip: true
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineVariant, 0.45)

                    // Image Preview
                    Image {
                        id: thumbImg
                        anchors.fill: parent
                        source: ScreenshotState.activeFilePath ? "file://" + ScreenshotState.activeFilePath : ""
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        asynchronous: true
                        cache: false
                    }

                    // Fallback camera/document icon for OCR mode without image
                    LunarIcon {
                        anchors.centerIn: parent
                        size: 24
                        icon: ScreenshotState.shotType === "ocr" ? "document_scanner" : "photo_camera"
                        color: Theme.primary
                        visible: !thumbImg.source || thumbImg.status !== Image.Ready
                    }

                    // Hover open overlay
                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: Qt.alpha(Theme.shadow, thumbAreaHover.hovered ? 0.38 : 0.0)
                        Behavior on color { ColorAnimation { duration: 150 } }

                        LunarIcon {
                            anchors.centerIn: parent
                            size: 20
                            icon: "visibility"
                            color: Theme.text
                            visible: thumbAreaHover.hovered && thumbImg.status === Image.Ready
                        }
                    }

                    HoverHandler { id: thumbAreaHover }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ScreenshotState.openViewer()
                    }
                }

                // ─── Center Meta Info ───────────────────────────────────────
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 3

                    // Title Row
                    RowLayout {
                        spacing: 6

                        LunarIcon {
                            size: 15
                            icon: ScreenshotState.copyDone ? "check_circle" : "photo_camera"
                            color: ScreenshotState.copyDone ? Theme.primary : Theme.surfaceForeground
                        }

                        Text {
                            text: ScreenshotState.statusMessage
                            color: Theme.surfaceForeground
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            font.family: Fonts.robotoFlexFamily
                            renderType: Text.NativeRendering
                            elide: Text.ElideRight
                        }
                    }

                    // Subtitle Dimensions
                    Text {
                        text: ScreenshotState.activeFilePath
                            ? `${ScreenshotState.shotDimensionsText} • Auto-saved`
                            : "Copied to clipboard"
                        color: Qt.alpha(Theme.surfaceForeground, 0.65)
                        font.pixelSize: 11
                        font.weight: Font.Normal
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                        elide: Text.ElideRight
                    }

                    // Auto-Dismiss Progress Bar
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.maximumWidth: 140
                        height: 2.5
                        radius: 1.25
                        color: Qt.alpha(Theme.outlineVariant, 0.28)

                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            radius: parent.radius
                            width: parent.width * ScreenshotState.progressFraction
                            color: pillHover.hovered ? Theme.secondary : Theme.primary

                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }
                }

                // ─── Action Buttons ─────────────────────────────────────────
                RowLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4

                    // 1. Copy Image to Clipboard
                    Rectangle {
                        implicitWidth: 32
                        implicitHeight: 32
                        radius: 16
                        visible: !!ScreenshotState.activeFilePath
                        color: copyBtnHover.hovered
                            ? Qt.alpha(Theme.primary, 0.22)
                            : Qt.alpha(Theme.surfaceContainerHigh, 0.45)

                        LunarIcon {
                            anchors.centerIn: parent
                            size: 16
                            icon: ScreenshotState.copyDone ? "done" : "content_copy"
                            color: copyBtnHover.hovered ? Theme.primary : Theme.surfaceForeground
                        }

                        HoverHandler { id: copyBtnHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ScreenshotState.copyToClipboard()
                        }
                    }

                    // 2. Extract Text (OCR)
                    Rectangle {
                        implicitWidth: 32
                        implicitHeight: 32
                        radius: 16
                        visible: !!ScreenshotState.activeFilePath && ScreenshotState.shotType !== "ocr"
                        color: ocrBtnHover.hovered
                            ? Qt.alpha(Theme.tertiary, 0.22)
                            : Qt.alpha(Theme.surfaceContainerHigh, 0.45)

                        LunarIcon {
                            anchors.centerIn: parent
                            size: 16
                            icon: ScreenshotState.ocrRunning ? "hourglass_top" : (ScreenshotState.ocrDone ? "done_all" : "text_fields")
                            color: ocrBtnHover.hovered ? Theme.tertiary : Theme.surfaceForeground
                        }

                        HoverHandler { id: ocrBtnHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ScreenshotState.runOcr()
                        }
                    }

                    // 3. Annotate / Markup (Satty)
                    Rectangle {
                        implicitWidth: 32
                        implicitHeight: 32
                        radius: 16
                        visible: !!ScreenshotState.activeFilePath
                        color: editBtnHover.hovered
                            ? Qt.alpha(Theme.secondary, 0.22)
                            : Qt.alpha(Theme.surfaceContainerHigh, 0.45)

                        LunarIcon {
                            anchors.centerIn: parent
                            size: 16
                            icon: "draw"
                            color: editBtnHover.hovered ? Theme.secondary : Theme.surfaceForeground
                        }

                        HoverHandler { id: editBtnHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ScreenshotState.editWithSatty()
                        }
                    }

                    // 4. Open in Folder
                    Rectangle {
                        implicitWidth: 32
                        implicitHeight: 32
                        radius: 16
                        visible: !!ScreenshotState.activeFilePath
                        color: folderBtnHover.hovered
                            ? Qt.alpha(Theme.primary, 0.22)
                            : Qt.alpha(Theme.surfaceContainerHigh, 0.45)

                        LunarIcon {
                            anchors.centerIn: parent
                            size: 16
                            icon: "folder_open"
                            color: folderBtnHover.hovered ? Theme.primary : Theme.surfaceForeground
                        }

                        HoverHandler { id: folderBtnHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ScreenshotState.openInFolder()
                        }
                    }

                    // 5. Discard / Delete
                    Rectangle {
                        implicitWidth: 32
                        implicitHeight: 32
                        radius: 16
                        visible: !!ScreenshotState.activeFilePath
                        color: delBtnHover.hovered
                            ? Qt.alpha(Theme.error, 0.22)
                            : Qt.alpha(Theme.surfaceContainerHigh, 0.45)

                        LunarIcon {
                            anchors.centerIn: parent
                            size: 16
                            icon: "delete"
                            color: delBtnHover.hovered ? Theme.error : Theme.surfaceForeground
                        }

                        HoverHandler { id: delBtnHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ScreenshotState.discard()
                        }
                    }

                    // 6. Dismiss / Close
                    Rectangle {
                        implicitWidth: 28
                        implicitHeight: 28
                        radius: 14
                        color: closeBtnHover.hovered
                            ? Qt.alpha(Theme.surfaceVariantForeground, 0.25)
                            : "transparent"

                        LunarIcon {
                            anchors.centerIn: parent
                            size: 14
                            icon: "close"
                            color: Qt.alpha(Theme.surfaceForeground, 0.55)
                        }

                        HoverHandler { id: closeBtnHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ScreenshotState.dismiss()
                        }
                    }
                }
            }
        }
    }
}
