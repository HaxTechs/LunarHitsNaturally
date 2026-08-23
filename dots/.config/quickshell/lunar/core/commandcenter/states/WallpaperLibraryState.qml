pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "../../.."

Singleton {
    id: root

    property string selectedPath: ""
    property bool hasLoadedWallpapers: false
    property bool loading: false
    property bool refreshing: false
    property string debugScanCommand: ""
    property string debugScanOutput: ""
    property string debugScanError: ""
    property int debugLastExitCode: 0
    property int debugLastScanCount: 0
    property string debugDirectorySignature: ""
    property string lastDirectorySignature: ""
    property var existingScanDirectories: []
    property var wallpapers: []

    readonly property list<string> staticExtensions: ["jpg", "jpeg", "png", "webp", "avif", "bmp", "gif", "svg"]
    readonly property list<string> videoExtensions: ["mp4", "webm", "mkv", "avi", "mov"]
    readonly property var scanDirectories: [
        `${Paths.homeRoot}/Pictures/Wallpaper`,
        `${Paths.homeRoot}/Pictures/wallpaper`,
        `${Paths.homeRoot}/Pictures/Wallpapers`,
        `${Paths.homeRoot}/Pictures/wallpapers`
    ]

    function fileExtension(path) {
        const match = (path || "").match(/\.([^.\/]+)$/)
        return match ? match[1].toLowerCase() : ""
    }

    function mediaKindFor(path) {
        return root.videoExtensions.includes(root.fileExtension(path)) ? "video" : "static"
    }

    function selectPath(path) {
        root.selectedPath = path || ""
    }

    function ensureLoaded() {
        if (root.hasLoadedWallpapers || root.loading)
            return

        root.refresh(true)
    }

    function refresh(forceForeground = false) {
        if (directoryMetadataProcess.running || scanProcess.running)
            return

        if (!root.hasLoadedWallpapers || forceForeground) {
            root.loading = true
            root.refreshing = false
        } else {
            root.loading = false
            root.refreshing = true
        }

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

    function quoteForShell(value) {
        return `"${(value || "").replace(/(["\\$`])/g, "\\$1")}"`
    }

    function finalizeIdle() {
        root.loading = false
        root.refreshing = false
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

        root.finalizeIdle()
    }

    function runWallpaperScan(directories) {
        root.existingScanDirectories = directories || []

        if (root.existingScanDirectories.length === 0) {
            root.debugScanCommand = "no existing wallpaper directories found"
            root.debugScanOutput = ""
            root.debugScanError = ""
            root.debugLastExitCode = 0
            root.debugLastScanCount = 0
            root.wallpapers = []
            root.hasLoadedWallpapers = true
            root.finalizeIdle()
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

        root.debugScanCommand = command
        root.debugScanError = ""
        root.debugLastScanCount = root.wallpapers.length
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
            root.finalizeIdle()
            return
        }

        root.lastDirectorySignature = nextSignature
        root.runWallpaperScan(nextDirectories)
    }

    Process {
        id: directoryMetadataProcess

        onExited: exitCode => {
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

        onExited: exitCode => {
            root.debugLastExitCode = exitCode
            if (exitCode !== 0)
                root.finalizeIdle()
        }

        stdout: StdioCollector {
            onStreamFinished: root.ingestScanOutput(text)
        }

        stderr: StdioCollector {
            onStreamFinished: root.debugScanError = text || ""
        }
    }
}
