pragma ComponentBehavior: Bound

import QtQuick
import Qt5Compat.GraphicalEffects

import "../../../components/nav"
import "../../../components/shapes"
import "../../../theme"

MouseArea {
    id: root

    required property string filePath
    required property string fileName
    required property string shapeKey
    required property string mediaKind
    property bool selected: false
    signal activated()

    readonly property bool isVideo: root.mediaKind === "video"
    readonly property string fileUrl: `file://${root.filePath}`

    implicitWidth: 178
    implicitHeight: 210
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.activated()

    Behavior on scale {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    scale: pressed ? 0.985 : 1

    Column {
        anchors.fill: parent
        spacing: 10

        Item {
            id: previewRoot
            width: parent.width
            height: width

            MaterialShape {
                id: borderShape
                anchors.fill: parent
                insetRatio: 0
                preserveAspectRatio: false
                shapeKey: root.shapeKey
                fillColor: root.selected
                    ? Qt.alpha(Theme.primary, 0.95)
                    : Qt.alpha(root.containsMouse ? Theme.outline : Theme.outlineSoft, 0.85)
            }

            MaterialShape {
                id: maskShape
                anchors.fill: previewFill
                insetRatio: 0
                preserveAspectRatio: false
                shapeKey: root.shapeKey
                fillColor: "white"
                visible: false
            }

            Item {
                id: previewFill
                anchors.fill: parent
                anchors.margins: 1.5

                Image {
                    id: previewImage
                    anchors.fill: parent
                    visible: !root.isVideo
                    asynchronous: true
                    cache: false
                    fillMode: Image.PreserveAspectCrop
                    source: root.isVideo ? "" : root.fileUrl
                    sourceSize.width: Math.max(256, width * 2)
                    sourceSize.height: Math.max(256, height * 2)
                    layer.enabled: true
                    layer.smooth: true
                    layer.effect: OpacityMask {
                        maskSource: maskShape
                    }
                }

                Rectangle {
                    id: videoPreview
                    anchors.fill: parent
                    visible: root.isVideo || previewImage.status === Image.Error
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.alpha(Theme.secondaryContainer, 0.95) }
                        GradientStop { position: 1.0; color: Qt.alpha(Theme.tertiaryContainer, 0.95) }
                    }
                    layer.enabled: true
                    layer.smooth: true
                    layer.effect: OpacityMask {
                        maskSource: maskShape
                    }

                    Rectangle {
                        width: 42
                        height: 42
                        radius: 14
                        anchors.centerIn: parent
                        color: Qt.alpha(Theme.surfaceContainerHighest, 0.44)
                        border.width: 1
                        border.color: Qt.alpha(Theme.outlineVariant, 0.5)

                        ShellIcon {
                            anchors.centerIn: parent
                            iconName: root.isVideo ? "video-x-generic" : "image-missing"
                            iconColor: Theme.backgroundForeground
                            implicitSize: 22
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Qt.alpha(root.containsMouse ? Theme.scrim : "black", root.containsMouse ? 0.08 : 0.02)
                    visible: root.containsMouse || root.selected
                    layer.enabled: true
                    layer.smooth: true
                    layer.effect: OpacityMask {
                        maskSource: maskShape
                    }
                }
            }
        }

        Text {
            width: parent.width
            text: root.fileName
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            color: Theme.backgroundForeground
            opacity: root.selected ? 1 : 0.8
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
    }
}
