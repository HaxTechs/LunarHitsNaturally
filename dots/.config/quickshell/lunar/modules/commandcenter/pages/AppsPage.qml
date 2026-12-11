pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import "../../../components/nav"
import "../../../components/shapes"
import "../../.."
import "../../../theme"
import "../components"

Item {
    id: root

    property string searchQuery: ""
    readonly property var searchResult: AppSearchService.search(root.searchQuery)
    readonly property int visibleCount: root.searchResult.count

    readonly property real tileSpacing: 16
    readonly property real minTileWidth: 96
    readonly property int columns: Math.max(2, Math.floor((root.width + root.tileSpacing) / (root.minTileWidth + root.tileSpacing)))
    readonly property real tileWidth: Math.max(80, Math.floor((root.width - root.tileSpacing * (root.columns - 1)) / root.columns))

    function shapeFor(entry) {
        const basis = (entry && (entry.id || entry.name)) || ""
        let hash = 0
        for (let i = 0; i < basis.length; i++)
            hash = ((hash * 31) + basis.charCodeAt(i)) >>> 0

        const keys = ConfigStore.materialShapeKeys
        return keys[hash % keys.length]
    }

    function isMatch(entry) {
        if (!root.searchQuery)
            return true
        const matched = root.searchResult.matched
        return matched ? matched.has(entry.id || entry.name) : true
    }

    function isTopMatch(entry) {
        return !!root.searchQuery && root.topMatchingApp === entry
    }

    readonly property var bestMatchingApp: root.searchResult.top
    readonly property var topMatchingApp: gridViewport.model && gridViewport.currentIndex >= 0 && gridViewport.model.length > 0 ? gridViewport.model[gridViewport.currentIndex] : null

    function navigateLeft() { gridViewport.moveCurrentIndexLeft() }
    function navigateRight() { gridViewport.moveCurrentIndexRight() }
    function navigateUp() { gridViewport.moveCurrentIndexUp() }
    function navigateDown() { gridViewport.moveCurrentIndexDown() }

    GridView {
        id: gridViewport
        width: root.width + root.tileSpacing
        height: root.height
        clip: true
        z: 0

        cellWidth: root.tileWidth + root.tileSpacing
        cellHeight: 136 + root.tileSpacing
        keyNavigationWraps: false

        boundsBehavior: Flickable.OvershootBounds
        boundsMovement: Flickable.FollowBoundsBehavior
        flickDeceleration: 2400
        maximumFlickVelocity: 9600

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

        model: AppSearchService.query(root.searchQuery)

        onModelChanged: {
            if (root.searchQuery && root.bestMatchingApp && gridViewport.model) {
                for (let i = 0; i < gridViewport.count; i++) {
                    if (gridViewport.model[i] === root.bestMatchingApp) {
                        gridViewport.currentIndex = i
                        return
                    }
                }
            }
            gridViewport.currentIndex = 0
        }

        header: Item {
            width: root.width
            height: Variables.ccPageContentTop + 20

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
                    text: root.visibleCount + (root.visibleCount === 1 ? " application available" : " applications available")
                    color: Qt.alpha(Theme.surfaceVariantForeground, 0.78)
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
            }
        }

        delegate: Item {
            id: tile
            required property var modelData
            required property int index

            readonly property bool isTop: gridViewport.currentIndex === index

            width: root.tileWidth
            height: 136

            MouseArea {
                id: tileMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    OsdState.launchApp(tile.modelData.name || "", AppSearchService.getIconPath(tile.modelData) || "")
                    tile.modelData.execute()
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
                        shapeKey: root.shapeFor(tile.modelData)
                        fillColor: Qt.alpha(Theme.primary, tile.isTop ? 0.4 : 0.24)
                        preserveAspectRatio: true
                        insetRatio: 0
                        opacity: (tileMouse.containsMouse || tile.isTop) ? 1 : 0
                        scale: tileMouse.containsMouse ? (tileMouse.pressed ? 0.95 : 1.06) : (tile.isTop ? 1.02 : 0.72)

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
                        source: AppSearchService.getIconPath(tile.modelData)
                    }
                }

                Text {
                    anchors.top: iconContainer.bottom
                    anchors.topMargin: 6
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 8
                    text: tile.modelData.name || ""
                    color: (tileMouse.containsMouse || tile.isTop) ? Theme.primary : Theme.backgroundForeground
                    font.pixelSize: 12
                    font.weight: (tileMouse.containsMouse || tile.isTop) ? Font.Bold : Font.Medium
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 12
        visible: root.visibleCount === 0

        ShellIcon {
            Layout.alignment: Qt.AlignHCenter
            iconName: "search"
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