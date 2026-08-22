pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell

import "../../../components/nav"
import "../../../core"
import "../../../theme"
import "../components"

Item {
    id: root

    property string searchQuery: ""
    property string wallMode: "static"
    property int focusedIndex: -1
    readonly property int columns: 3

    readonly property list<string> allowedShapes: [
        "circle",
        "square",
        "slanted",
        "arch",
        "semicircle",
        "oval",
        "pill",
        "triangle",
        "arrow",
        "fan",
        "pentagon",
        "gem",
        "verysunny",
        "sunny",
        "cookie4",
        "clover4",
        "clover8",
        "ghostish",
        "pixelcircle",
        "pixeltriangle",
        "bun",
        "heart"
    ]
    readonly property var wallModeItems: [
        { id: "static", icon: "image-x-generic", label: "Static Walls" },
        { id: "video", icon: "video-x-generic", label: "Live Walls" }
    ]
    readonly property string normalizedQuery: root.searchQuery.trim().toLowerCase()
    readonly property var filteredWalls: WallpaperLibraryState.wallpapers.filter(entry => root.matchesFilters(entry))
    readonly property real tileSpacing: 18
    // Keep focused tiles, which scale up slightly, clear of the Flickable's clipped edges.
    readonly property real gridHorizontalGutter: 6
    readonly property real tileWidth: Math.max(154, Math.floor((gridViewport.width - root.gridHorizontalGutter * 2 - root.tileSpacing * 2) / 3))
    readonly property bool showLoadingState: WallpaperLibraryState.loading && !WallpaperLibraryState.hasLoadedWallpapers
    readonly property bool showEmptyState: !root.showLoadingState && WallpaperLibraryState.hasLoadedWallpapers && root.filteredWalls.length === 0
    readonly property bool showDebugPanel: WallpaperLibraryState.debugLastExitCode !== 0 || WallpaperLibraryState.debugScanError.trim().length > 0
    readonly property color titleColor: root.wallMode === "video" ? Theme.secondaryContainerForeground : Theme.tertiary

    onFilteredWallsChanged: {
        root.updateFocusedIndexOnFilterChange()
    }

    function updateFocusedIndexOnFilterChange() {
        if (!root.filteredWalls || root.filteredWalls.length === 0) {
            root.focusedIndex = -1
            return
        }
        if (root.focusedIndex < 0 || root.focusedIndex >= root.filteredWalls.length) {
            root.updateFocusedToSelected()
        }
    }

    function updateFocusedToSelected() {
        if (!root.filteredWalls || root.filteredWalls.length === 0) {
            root.focusedIndex = -1
            return
        }
        const idx = root.filteredWalls.findIndex(w => w.path === WallpaperLibraryState.selectedPath)
        root.focusedIndex = idx >= 0 ? idx : 0
    }

    function navigateLeft() {
        if (!root.filteredWalls || root.filteredWalls.length === 0) return
        if (root.focusedIndex < 0) root.focusedIndex = 0
        else root.focusedIndex = Math.max(0, root.focusedIndex - 1)
        root.ensureFocusedVisible()
    }

    function navigateRight() {
        if (!root.filteredWalls || root.filteredWalls.length === 0) return
        if (root.focusedIndex < 0) root.focusedIndex = 0
        else root.focusedIndex = Math.min(root.filteredWalls.length - 1, root.focusedIndex + 1)
        root.ensureFocusedVisible()
    }

    function navigateUp() {
        if (!root.filteredWalls || root.filteredWalls.length === 0) return
        if (root.focusedIndex < 0) root.focusedIndex = 0
        else root.focusedIndex = Math.max(0, root.focusedIndex - root.columns)
        root.ensureFocusedVisible()
    }

    function navigateDown() {
        if (!root.filteredWalls || root.filteredWalls.length === 0) return
        if (root.focusedIndex < 0) root.focusedIndex = 0
        else root.focusedIndex = Math.min(root.filteredWalls.length - 1, root.focusedIndex + root.columns)
        root.ensureFocusedVisible()
    }

    function applyFocusedWallpaper() {
        if (root.focusedIndex >= 0 && root.focusedIndex < root.filteredWalls.length) {
            root.applyWallpaper(root.filteredWalls[root.focusedIndex])
        }
    }

    function ensureFocusedVisible() {
        if (root.focusedIndex < 0 || root.focusedIndex >= root.filteredWalls.length) return
        const tileItem = wallsRepeater.itemAt(root.focusedIndex)
        if (!tileItem) return

        const itemY = wallsFlow.y + tileItem.y
        const itemHeight = tileItem.height
        const itemBottom = itemY + itemHeight
        const topMargin = 80
        const bottomMargin = 80

        if (itemY < gridViewport.contentY + topMargin) {
            gridViewport.wheelTargetY = gridViewport.clampContentY(itemY - topMargin)
            wheelScrollAnimation.to = gridViewport.wheelTargetY
            wheelScrollAnimation.restart()
        } else if (itemBottom > gridViewport.contentY + gridViewport.height - bottomMargin) {
            gridViewport.wheelTargetY = gridViewport.clampContentY(itemBottom - gridViewport.height + bottomMargin)
            wheelScrollAnimation.to = gridViewport.wheelTargetY
            wheelScrollAnimation.restart()
        }
    }

    function shapeFor(entry) {
        const basis = entry.fileName || entry.path || ""
        let hash = 0

        for (let i = 0; i < basis.length; i++)
            hash = ((hash * 31) + basis.charCodeAt(i)) >>> 0

        return root.allowedShapes[hash % root.allowedShapes.length]
    }

    function matchesFilters(entry) {
        if (root.wallMode !== entry.kind)
            return false

        if (!root.normalizedQuery)
            return true

        return entry.fileName.toLowerCase().includes(root.normalizedQuery)
            || entry.extension.toLowerCase().includes(root.normalizedQuery)
    }

    function applyWallpaper(entry) {
        if (!entry || entry.kind !== "static")
            return

        WallpaperLibraryState.selectPath(entry.path)
        Quickshell.execDetached([`${Paths.configRoot}/hypr/hyprland/scripts/wallpaper.sh`, "set", entry.path])
    }

    Component.onCompleted: {
        WallpaperLibraryState.ensureLoaded()
        root.updateFocusedToSelected()
    }

    Connections {
        target: CommandCenterState

        function onCurrentPageChanged() {
            if (CommandCenterState.currentPage === "wallpapers") {
                WallpaperLibraryState.refresh()
                root.updateFocusedToSelected()
            }
        }

        function onVisibleChanged() {
            if (CommandCenterState.visible && CommandCenterState.currentPage === "wallpapers") {
                WallpaperLibraryState.refresh()
                root.updateFocusedToSelected()
            }
        }
    }

    PillNavBar {
        id: wallModeBar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 14
        z: 3
        items: root.wallModeItems
        currentItemId: root.wallMode
        buttonHeight: 34
        inactiveButtonWidth: 30
        activeHorizontalPadding: 18
        buttonSidePadding: 10
        buttonIconGap: 6
        iconSize: 18
        labelPixelSize: 12
        itemSpacing: 6
        backgroundHorizontalPadding: 5
        backgroundVerticalPadding: 5
        onItemRequested: itemId => {
            root.wallMode = itemId
            root.updateFocusedToSelected()
        }
    }

    RectangularShadow {
        anchors.centerIn: wallModeBar
        width: wallModeBar.width
        height: wallModeBar.height
        radius: height / 2
        blur: 22
        spread: 1
        offset: Qt.vector2d(0, 6)
        color: Qt.alpha(Theme.shadow, 0.74)
        cached: true
        z: 2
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
            implicitHeight: Math.max(wallsFlow.implicitHeight + 118, gridViewport.height)

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Variables.ccPageTitleTop
                text: "Wallpapers"
                color: Qt.alpha(root.titleColor, 0.92)
                font.pixelSize: 34
                font.weight: Font.DemiBold
                style: Text.Outline
                styleColor: Qt.alpha(root.titleColor, 0.08)
                renderType: Text.NativeRendering
            }

            Flow {
                id: wallsFlow
                x: root.gridHorizontalGutter
                width: parent.width - root.gridHorizontalGutter * 2
                y: Variables.ccPageContentTop
                spacing: root.tileSpacing

                Repeater {
                    id: wallsRepeater
                    model: root.filteredWalls

                    delegate: WallpaperShapeTile {
                        required property var modelData
                        required property int index

                        width: root.tileWidth
                        filePath: modelData.path
                        fileName: modelData.fileName
                        mediaKind: modelData.kind
                        shapeKey: root.shapeFor(modelData)
                        selected: WallpaperLibraryState.selectedPath === modelData.path
                        focused: root.focusedIndex === index
                        onActivated: {
                            root.focusedIndex = index
                            root.applyWallpaper(modelData)
                        }
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                width: Math.min(parent.width - 48, 420)
                spacing: 14
                visible: root.showEmptyState

                Item {
                    width: parent.width
                    height: 88

                    Text {
                        id: oopsBack
                        anchors.centerIn: parent
                        text: "Oops!"
                        rotation: -7
                        color: Qt.alpha(Theme.primaryContainer, 0.9)
                        font.pixelSize: 56
                        font.bold: true
                        font.family: "Sans Serif"
                        style: Text.Outline
                        styleColor: Qt.alpha(Theme.primary, 0.08)
                        renderType: Text.NativeRendering
                    }

                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -2
                        text: "Oops!"
                        rotation: -7
                        color: Theme.backgroundForeground
                        font.pixelSize: 56
                        font.bold: true
                        font.family: "Sans Serif"
                        renderType: Text.NativeRendering
                    }
                }

                Text {
                    width: parent.width
                    text: root.normalizedQuery
                        ? `No ${root.wallMode === "video" ? "live" : "static"} walls found for "${root.searchQuery}"`
                        : `No ${root.wallMode === "video" ? "live" : "static"} walls found in ~/Pictures/Wallpaper(s)`
                    color: Theme.surfaceVariantForeground
                    opacity: 0.86
                    font.pixelSize: 14
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                }

                Rectangle {
                    width: parent.width
                    radius: 18
                    color: Qt.alpha(Theme.surfaceContainer, 0.36)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineSoft, 0.22)
                    implicitHeight: debugColumn.implicitHeight + 18
                    visible: root.showDebugPanel

                    Column {
                        id: debugColumn
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 6

                        Text {
                            text: `debug: ${WallpaperLibraryState.debugLastScanCount} item(s), exit ${WallpaperLibraryState.debugLastExitCode}`
                            color: Theme.backgroundForeground
                            font.pixelSize: 12
                            font.bold: true
                            renderType: Text.NativeRendering
                        }

                        Text {
                            width: parent.width
                            text: `dirs: ${(WallpaperLibraryState.existingScanDirectories.length > 0 ? WallpaperLibraryState.existingScanDirectories : WallpaperLibraryState.scanDirectories).join("  |  ")}`
                            color: Qt.alpha(Theme.surfaceVariantForeground, 0.9)
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                            renderType: Text.NativeRendering
                        }

                        Text {
                            width: parent.width
                            visible: WallpaperLibraryState.debugDirectorySignature.length > 0
                            text: `signature: ${WallpaperLibraryState.debugDirectorySignature.split("\n").join(" | ")}`
                            color: Qt.alpha(Theme.surfaceVariantForeground, 0.72)
                            font.pixelSize: 10
                            wrapMode: Text.Wrap
                            renderType: Text.NativeRendering
                        }

                        Text {
                            width: parent.width
                            visible: WallpaperLibraryState.debugScanError.length > 0
                            text: `stderr: ${WallpaperLibraryState.debugScanError.trim()}`
                            color: Qt.alpha(Theme.errorContainerForeground, 0.92)
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                            renderType: Text.NativeRendering
                        }

                        Text {
                            width: parent.width
                            visible: WallpaperLibraryState.debugScanCommand.length > 0
                            text: `cmd: ${WallpaperLibraryState.debugScanCommand}`
                            color: Qt.alpha(Theme.surfaceVariantForeground, 0.7)
                            font.pixelSize: 10
                            wrapMode: Text.Wrap
                            renderType: Text.NativeRendering
                        }

                        Text {
                            width: parent.width
                            text: WallpaperLibraryState.debugScanOutput.trim().length > 0
                                ? `sample: ${WallpaperLibraryState.debugScanOutput.trim().split("\n").slice(0, 3).join(" | ")}`
                                : "sample: no scan output yet"
                            color: Qt.alpha(Theme.surfaceVariantForeground, 0.86)
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }

            Column {
                id: loadingColumn
                anchors.centerIn: parent
                width: Math.min(parent.width - 56, 360)
                spacing: 12
                visible: root.showLoadingState

                Repeater {
                    model: 2

                    delegate: Rectangle {
                        required property int index

                        width: loadingColumn.width
                        height: index === 0 ? 26 : 18
                        radius: height / 2
                        color: Qt.alpha(Theme.surfaceContainerHighest, index === 0 ? 0.48 : 0.3)
                    }
                }

                Grid {
                    width: parent.width
                    columns: 3
                    rowSpacing: root.tileSpacing
                    columnSpacing: root.tileSpacing

                    Repeater {
                        model: 6

                        delegate: Rectangle {
                            required property int index

                            width: root.tileWidth
                            height: width + 22
                            radius: 28
                            color: Qt.alpha(Theme.surfaceContainerHigh, 0.22)
                            border.width: 1
                            border.color: Qt.alpha(Theme.outlineSoft, 0.12)
                        }
                    }
                }
            }
        }
    }
}
