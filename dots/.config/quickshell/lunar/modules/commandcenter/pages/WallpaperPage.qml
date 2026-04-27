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
    property string debugScanCommand: ""
    property string debugScanOutput: ""
    property string debugScanError: ""
    property int debugLastExitCode: 0
    property int debugLastScanCount: 0
    property string debugDirectorySignature: ""
    property bool hasLoadedWallpapers: false
    property string lastDirectorySignature: ""
    property var existingScanDirectories: []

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
        root.debugScanOutput = output || ""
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
        root.debugLastScanCount = nextWalls.length
        root.hasLoadedWallpapers = true

        if (root.selectedPath && !nextWalls.some(entry => entry.path === root.selectedPath))
            root.selectedPath = ""
    }

    function quoteForShell(value) {
        return `"${(value || "").replace(/(["\\$`])/g, "\\$1")}"`
    }

    function runWallpaperScan(directories) {
        root.existingScanDirectories = directories || []

        if (root.existingScanDirectories.length === 0) {
            root.ingestScanOutput("")
            root.debugScanCommand = "no existing wallpaper directories found"
            root.debugLastExitCode = 0
            return
        }

        const quotedDirs = root.existingScanDirectories.map(dir => root.quoteForShell(dir)).join(" ")
        const staticPattern = root.staticExtensions.map(ext => `-iname '*.${ext}'`).join(" -o ")
        const videoPattern = root.videoExtensions.map(ext => `-iname '*.${ext}'`).join(" -o ")
        const command = `
for dir in ${quotedDirs}; do
    [ -d "$dir" ] || continue
    find "$dir" -maxdepth 1 -type f \\( ${staticPattern} -o ${videoPattern} \\) -print
done 2>/dev/null | sort -fu
        `.trim()

        root.debugScanCommand = command.trim()
        root.debugScanError = ""
        root.debugScanOutput = ""
        root.debugLastScanCount = 0
        scanProcess.exec(["bash", "-lc", command])
    }

    function ingestDirectoryMetadata(output) {
        const lines = (output || "").split("\n")
        const nextDirectories = []
        const signatureParts = []
        const seen = {}

        for (let i = 0; i < lines.length; i++) {
            const line = lines[i].trim()
            if (!line)
                continue

            const separatorIndex = line.lastIndexOf("|")
            if (separatorIndex <= 0)
                continue

            const dirPath = line.slice(0, separatorIndex)
            const mtime = line.slice(separatorIndex + 1)
            if (!dirPath || seen[dirPath])
                continue

            seen[dirPath] = true
            nextDirectories.push(dirPath)
            signatureParts.push(`${dirPath}|${mtime}`)
        }

        const nextSignature = signatureParts.join("\n")
        root.existingScanDirectories = nextDirectories
        root.debugDirectorySignature = nextSignature

        if (root.hasLoadedWallpapers && nextSignature === root.lastDirectorySignature) {
            root.debugScanCommand = `cache hit: skipped rescan for ${nextDirectories.length} director${nextDirectories.length === 1 ? "y" : "ies"}`
            root.debugLastExitCode = 0
            return
        }

        root.lastDirectorySignature = nextSignature
        root.runWallpaperScan(nextDirectories)
    }

    function refreshWallpapers() {
        const quotedDirs = root.scanDirectories.map(dir => root.quoteForShell(dir)).join(" ")
        const command = `
for dir in ${quotedDirs}; do
    [ -d "$dir" ] || continue
    if mtime=$(stat -c %Y "$dir" 2>/dev/null); then
        printf '%s|%s\\n' "$dir" "$mtime"
    else
        mtime=$(stat -f %m "$dir" 2>/dev/null || printf '0')
        printf '%s|%s\\n' "$dir" "$mtime"
    fi
done
        `.trim()

        directoryMetadataProcess.exec(["bash", "-lc", command])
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
        id: directoryMetadataProcess

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                root.debugLastExitCode = exitCode
        }

        stdout: StdioCollector {
            onStreamFinished: root.ingestDirectoryMetadata(text)
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text && text.trim().length > 0)
                    root.debugScanError = text
            }
        }
    }

    Process {
        id: scanProcess

        onExited: (exitCode, exitStatus) => {
            root.debugLastExitCode = exitCode
        }

        stdout: StdioCollector {
            onStreamFinished: root.ingestScanOutput(text)
        }

        stderr: StdioCollector {
            onStreamFinished: root.debugScanError = text || ""
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 18

        PillNavBar {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: -10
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
                    width: Math.min(parent.width - 48, 420)
                    spacing: 14
                    visible: root.filteredWalls.length === 0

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

                        Column {
                            id: debugColumn
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6

                            Text {
                                text: `debug: ${root.debugLastScanCount} item(s), exit ${root.debugLastExitCode}`
                                color: Theme.backgroundForeground
                                font.pixelSize: 12
                                font.bold: true
                                renderType: Text.NativeRendering
                            }

                            Text {
                                width: parent.width
                                text: `dirs: ${(root.existingScanDirectories.length > 0 ? root.existingScanDirectories : root.scanDirectories).join("  |  ")}`
                                color: Qt.alpha(Theme.surfaceVariantForeground, 0.9)
                                font.pixelSize: 11
                                wrapMode: Text.Wrap
                                renderType: Text.NativeRendering
                            }

                            Text {
                                width: parent.width
                                visible: root.debugDirectorySignature.length > 0
                                text: `signature: ${root.debugDirectorySignature.split("\n").join(" | ")}`
                                color: Qt.alpha(Theme.surfaceVariantForeground, 0.72)
                                font.pixelSize: 10
                                wrapMode: Text.Wrap
                                renderType: Text.NativeRendering
                            }

                            Text {
                                width: parent.width
                                visible: root.debugScanError.length > 0
                                text: `stderr: ${root.debugScanError.trim()}`
                                color: Qt.alpha(Theme.errorContainerForeground, 0.92)
                                font.pixelSize: 11
                                wrapMode: Text.Wrap
                                renderType: Text.NativeRendering
                            }

                            Text {
                                width: parent.width
                                visible: root.debugScanCommand.length > 0
                                text: `cmd: ${root.debugScanCommand}`
                                color: Qt.alpha(Theme.surfaceVariantForeground, 0.7)
                                font.pixelSize: 10
                                wrapMode: Text.Wrap
                                renderType: Text.NativeRendering
                            }

                            Text {
                                width: parent.width
                                text: root.debugScanOutput.trim().length > 0
                                    ? `sample: ${root.debugScanOutput.trim().split("\n").slice(0, 3).join(" | ")}`
                                    : "sample: no scan output yet"
                                color: Qt.alpha(Theme.surfaceVariantForeground, 0.86)
                                font.pixelSize: 11
                                wrapMode: Text.Wrap
                                renderType: Text.NativeRendering
                            }
                        }
                    }
                }
            }
        }
    }
}
