pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

import "../../../components/nav"
import "../../../core"
import "../../../theme"
import "../components"

Item {
    id: root

    property string searchQuery: ""
    property string wallMode: "static"
    property string selectedPath: ""

    readonly property list<string> staticExtensions: ["jpg", "jpeg", "png", "webp", "avif", "bmp", "gif", "svg"]
    readonly property list<string> videoExtensions: ["mp4", "webm", "mkv", "avi", "mov"]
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
    readonly property var scanDirectories: [
        `${Paths.homeRoot}/Pictures/Wallpaper`,
        `${Paths.homeRoot}/Pictures/wallpaper`,
        `${Paths.homeRoot}/Pictures/Wallpapers`,
        `${Paths.homeRoot}/Pictures/wallpapers`
    ]
    readonly property string normalizedQuery: root.searchQuery.trim().toLowerCase()
    readonly property var filteredWalls: root.wallpapers.filter(entry => root.matchesFilters(entry))
    readonly property real tileSpacing: 18
    readonly property real tileWidth: Math.max(154, Math.floor((gridViewport.width - root.tileSpacing * 2) / 3))

    property var wallpapers: []

    function shapeFor(entry) {
        const basis = entry.fileName || entry.path || ""
        let hash = 0

        for (let i = 0; i < basis.length; i++)
            hash = ((hash * 31) + basis.charCodeAt(i)) >>> 0

        return root.allowedShapes[hash % root.allowedShapes.length]
    }

    function fileExtension(path) {
        const match = (path || "").match(/\.([^.\/]+)$/)
        return match ? match[1].toLowerCase() : ""
    }

    function mediaKindFor(path) {
        return root.videoExtensions.includes(root.fileExtension(path)) ? "video" : "static"
    }

    function matchesFilters(entry) {
        if (root.wallMode !== entry.kind)
            return false

        if (!root.normalizedQuery)
            return true

        return entry.fileName.toLowerCase().includes(root.normalizedQuery)
            || entry.extension.toLowerCase().includes(root.normalizedQuery)
    }

    function ingestScanOutput(output) {
        const lines = (output || "").split("\n")
        const nextWalls = []
        const seen = {}

        for (let i = 0; i < lines.length; i++) {
            const path = lines[i].trim()
            if (!path || seen[path])
                continue

            seen[path] = true
            const fileName = path.split("/").pop()
            const extension = root.fileExtension(path)

            nextWalls.push({
                path: path,
                fileName: fileName,
                extension: extension,
                kind: root.mediaKindFor(path)
            })
        }

        root.wallpapers = nextWalls

        if (root.selectedPath && !nextWalls.some(entry => entry.path === root.selectedPath))
            root.selectedPath = ""
    }

    function refreshWallpapers() {
        const quotedDirs = root.scanDirectories.map(dir => `"${dir.replace(/(["\\$`])/g, "\\$1")}"`).join(" ")
        const staticPattern = root.staticExtensions.map(ext => `-iname '*.${ext}'`).join(" -o ")
        const videoPattern = root.videoExtensions.map(ext => `-iname '*.${ext}'`).join(" -o ")
        const command = `
            for dir in ${quotedDirs}; do
                [ -d "$dir" ] || continue
                find "$dir" -maxdepth 1 -type f \\( ${staticPattern} -o ${videoPattern} \\) -print
            done | sort -fu
        `.replace(/\n/g, " ")

        scanProcess.running = false
        scanProcess.command = ["bash", "-lc", command]
        scanProcess.running = true
    }

    function applyWallpaper(entry) {
        if (!entry || entry.kind !== "static")
            return

        root.selectedPath = entry.path
        Quickshell.execDetached([`${Paths.configRoot}/hypr/hyprland/scripts/wallpaper.sh`, "set", entry.path])
    }

    Component.onCompleted: refreshWallpapers()

    Connections {
        target: CommandCenterState

        function onCurrentPageChanged() {
            if (CommandCenterState.currentPage === "wallpapers")
                root.refreshWallpapers()
        }
    }

    Process {
        id: scanProcess

        stdout: StdioCollector {
            onStreamFinished: root.ingestScanOutput(text)
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 18

        PillNavBar {
            Layout.alignment: Qt.AlignHCenter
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
            onItemRequested: itemId => root.wallMode = itemId
        }

        ScrollView {
            id: gridViewport
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            contentWidth: availableWidth

            Item {
                width: gridViewport.availableWidth
                implicitHeight: wallsFlow.implicitHeight

                Flow {
                    id: wallsFlow
                    width: parent.width
                    spacing: root.tileSpacing

                    Repeater {
                        model: root.filteredWalls

                        delegate: WallpaperShapeTile {
                            required property var modelData

                            width: root.tileWidth
                            filePath: modelData.path
                            fileName: modelData.fileName
                            mediaKind: modelData.kind
                            shapeKey: root.shapeFor(modelData)
                            selected: root.selectedPath === modelData.path
                            onActivated: root.applyWallpaper(modelData)
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 10
                    visible: root.filteredWalls.length === 0

                    ShellIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        iconName: root.wallMode === "video" ? "video-x-generic" : "image-x-generic"
                        iconColor: Qt.alpha(Theme.surfaceVariantForeground, 0.9)
                        implicitSize: 28
                    }

                    Text {
                        text: root.normalizedQuery
                            ? `No ${root.wallMode} walls found for "${root.searchQuery}"`
                            : `No ${root.wallMode} walls found in ~/Pictures/Wallpaper(s)`
                        color: Theme.surfaceVariantForeground
                        opacity: 0.86
                        font.pixelSize: 14
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }
}
