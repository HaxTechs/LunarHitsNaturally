pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import "../../../components/nav"
import "../../../components/shapes"
import "../../../core"
import "../../../theme"
import "../components"

Item {
    id: root

    property string searchQuery: ""
    readonly property var filteredApps: AppSearchService.query(root.searchQuery)
    readonly property var topMatchingApp: root.filteredApps.length > 0 ? root.filteredApps[0] : null

    readonly property real tileSpacing: 16
    readonly property int columns: 5
    readonly property real tileWidth: Math.max(100, Math.floor((gridViewport.width - root.tileSpacing * (root.columns - 1)) / root.columns))

    function shapeFor(entry) {
        const basis = (entry && (entry.id || entry.name)) || ""
        let hash = 0
        for (let i = 0; i < basis.length; i++)
            hash = ((hash * 31) + basis.charCodeAt(i)) >>> 0

        const keys = ConfigStore.materialShapeKeys
        return keys[hash % keys.length]
    }

    Flickable {
        id: gridViewport
        anchors.fill: parent
        clip: true
        z: 0
        pixelAligned: false
        acceptedButtons: Qt.NoButton
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.OvershootBounds
        boundsMovement: Flickable.FollowBoundsBehavior
        flickDeceleration: 2400
        maximumFlickVelocity: 9600
        contentWidth: width
        contentHeight: Math.max(contentSurface.implicitHeight, height)
        property real wheelTargetY: 0

        function clampContentY(value) {
            return Math.max(0, Math.min(value, Math.max(0, contentHeight - height)))
        }

        onMovementStarted: wheelTargetY = contentY
        onMovementEnded: wheelTargetY = contentY
        onContentYChanged: {
            if (!wheelScrollAnimation.running && !wheelHandler.active)
                wheelTargetY = contentY
        }

        WheelHandler {
            id: wheelHandler
            target: null
            orientation: Qt.Vertical
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

            onWheel: event => {
                const delta = event.pixelDelta.y !== 0 ? event.pixelDelta.y : event.angleDelta.y / 2
                const nextTarget = gridViewport.clampContentY(gridViewport.wheelTargetY - delta)

                gridViewport.wheelTargetY = nextTarget
                wheelScrollAnimation.to = nextTarget
                wheelScrollAnimation.restart()
                event.accepted = true
            }
        }

        NumberAnimation {
            id: wheelScrollAnimation
            target: gridViewport
            property: "contentY"
            duration: 220
            easing.type: Easing.OutCubic
        }

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }

        ScrollBar.horizontal: ScrollBar {
            policy: ScrollBar.AlwaysOff
        }

        Item {
            id: contentSurface
            width: gridViewport.width
            implicitHeight: Math.max(appsFlow.implicitHeight + Variables.ccPageContentTop + 140, gridViewport.height)

            ColumnLayout {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Variables.ccPageTitleTop
                spacing: 4

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Applications"
                    color: Qt.alpha(Theme.primary, 0.92)
                    font.pixelSize: 34
                    font.weight: Font.DemiBold
                    style: Text.Outline
                    styleColor: Qt.alpha(Theme.primary, 0.08)
                    renderType: Text.NativeRendering
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.filteredApps.length + (root.filteredApps.length === 1 ? " application available" : " applications available")
                    color: Qt.alpha(Theme.surfaceVariantForeground, 0.78)
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
            }

            Flow {
                id: appsFlow
                width: parent.width
                y: Variables.ccPageContentTop + 20
                spacing: root.tileSpacing

                Repeater {
                    model: root.filteredApps

                    delegate: Item {
                        required property var modelData

                        width: root.tileWidth
                        height: 136

                        MouseArea {
                            id: tileMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                modelData.execute()
                                CommandCenterState.close()
                            }

                            Item {
                                id: iconContainer
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: parent.top
                                anchors.topMargin: 4
                                width: 84
                                height: 84

                                MaterialShape {
                                    anchors.fill: parent
                                    shapeKey: root.shapeFor(modelData)
                                    fillColor: Qt.alpha(Theme.primary, 0.24)
                                    preserveAspectRatio: true
                                    insetRatio: 0
                                    opacity: tileMouse.containsMouse ? 1 : 0
                                    scale: tileMouse.containsMouse ? (tileMouse.pressed ? 0.95 : 1.06) : 0.72

                                    Behavior on opacity {
                                        NumberAnimation {
                                            duration: 180
                                            easing.type: Easing.OutCubic
                                        }
                                    }

                                    Behavior on scale {
                                        NumberAnimation {
                                            duration: 200
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }

                                IconImage {
                                    anchors.centerIn: parent
                                    implicitSize: 56
                                    source: AppSearchService.getIconPath(modelData)
                                }
                            }

                            Text {
                                anchors.top: iconContainer.bottom
                                anchors.topMargin: 6
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width - 8
                                text: modelData.name || ""
                                color: tileMouse.containsMouse ? Theme.primary : Theme.backgroundForeground
                                font.pixelSize: 12
                                font.weight: tileMouse.containsMouse ? Font.Bold : Font.Medium
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                renderType: Text.NativeRendering
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 12
                visible: root.filteredApps.length === 0

                ShellIcon {
                    Layout.alignment: Qt.AlignHCenter
                    iconName: "edit-find-symbolic"
                    iconColor: Qt.alpha(Theme.surfaceVariantForeground, 0.5)
                    implicitSize: 42
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.searchQuery ? `No applications found matching "${root.searchQuery}"` : "No applications installed"
                    color: Qt.alpha(Theme.surfaceVariantForeground, 0.8)
                    font.pixelSize: 14
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}
