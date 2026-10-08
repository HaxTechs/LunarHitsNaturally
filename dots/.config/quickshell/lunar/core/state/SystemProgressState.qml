pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Public state properties
    property bool active: false
    property real progress: 0.0      // 0.0 to 1.0
    property string title: ""        // "System Update", "Downloading", etc.
    property string detail: ""       // "65% • linux-cachyos", etc.
    property bool indeterminate: false
    property bool completed: false
    property string source: ""        // "ipc", "pacman", "download", "complete"

    // Internal tracking
    property bool ipcActive: false
    property int estimatedPacmanTotal: 15
    property int lastPacmanCount: 0

    // IPC File View: /tmp/lunar/progress.json
    FileView {
        id: ipcWatcher
        path: "/tmp/lunar/progress.json"
        watchChanges: true
        printErrors: false

        onFileChanged: reloadTimer.restart()
        onLoaded: root.parseIpc()
        onLoadFailed: {
            root.ipcActive = false
        }
    }

    Timer {
        id: reloadTimer
        interval: 60
        repeat: false
        onTriggered: ipcWatcher.reload()
    }

    function parseIpc() {
        try {
            const raw = ipcWatcher.text().trim()
            if (raw.length === 0) return
            const data = JSON.parse(raw)
            if (data && typeof data.active === "boolean") {
                root.ipcActive = data.active
                if (data.active) {
                    root.source = "ipc"
                    root.active = true
                    root.completed = false
                    root.progress = Math.max(0, Math.min(1, data.progress !== undefined ? Number(data.progress) : 0))
                    root.title = data.title || "Background Task"
                    root.detail = data.detail || (Math.round(root.progress * 100) + "%")
                    root.indeterminate = !!data.indeterminate
                } else if (data.completed) {
                    root.markCompleted(data.title || "Complete", data.detail || "Finished successfully")
                } else {
                    root.ipcActive = false
                    root.resetState()
                }
            }
        } catch (err) {
            // Ignore transient write errors
        }
    }

    // Helper function to trigger completion celebration
    function markCompleted(complTitle, complDetail) {
        if (root.completed) return
        root.completed = true
        root.source = "complete" // Clear source so pollProcess cannot re-trigger completion!
        root.progress = 1.0
        root.indeterminate = false
        root.title = complTitle || "Complete"
        root.detail = complDetail || "Finished successfully"
        completionResetTimer.restart()
    }

    function resetState() {
        root.completed = false
        root.active = false
        root.progress = 0
        root.title = ""
        root.detail = ""
        root.source = ""
        root.indeterminate = false
    }

    Timer {
        id: completionResetTimer
        interval: 1400
        repeat: false
        onTriggered: {
            root.resetState()
        }
    }

    // Background poller for Pacman / System updates and Browser downloads
    Timer {
        id: pollTimer
        interval: 1400
        repeat: true
        running: true
        onTriggered: {
            // Do not run if already busy running the process
            if (!pollProcess.running) {
                pollProcess.running = true
            }
        }
    }

    Process {
        id: pollProcess

        command: [
            "bash", "-c",
            "PAC_PID=$(pgrep -x pacman || pgrep -x yay || pgrep -x paru || true); " +
            "DB_LCK=0; " +
            "[ -f /var/lib/pacman/db.lck ] && DB_LCK=1; " +
            "if [ -n \"$PAC_PID\" ] || [ \"$DB_LCK\" -eq 1 ]; then " +
            "  PART_COUNT=$(ls -1 /var/cache/pacman/pkg/*.part 2>/dev/null | wc -l); " +
            "  LAST_PAC_LINE=$(grep -n '\\[PACMAN\\] Running' /var/log/pacman.log 2>/dev/null | tail -n 1); " +
            "  LINE_NUM=$(echo \"$LAST_PAC_LINE\" | cut -d: -f1); " +
            "  UPGRADED=0; INSTALLED=0; TX_STARTED=0; " +
            "  if [ -n \"$LINE_NUM\" ]; then " +
            "    TAIL_LOG=$(tail -n +$LINE_NUM /var/log/pacman.log 2>/dev/null); " +
            "    if echo \"$TAIL_LOG\" | grep -q '\\[ALPM\\] transaction started'; then " +
            "      TX_STARTED=1; " +
            "      UPGRADED=$(echo \"$TAIL_LOG\" | grep -c '\\[ALPM\\] upgraded ' || true); " +
            "      INSTALLED=$(echo \"$TAIL_LOG\" | grep -c '\\[ALPM\\] installed ' || true); " +
            "    fi; " +
            "  fi; " +
            "  CMD=\"\"; [ -n \"$PAC_PID\" ] && CMD=$(tr '\\0' ' ' < /proc/$PAC_PID/cmdline 2>/dev/null || true); " +
            "  echo \"PACMAN|$DB_LCK|$PART_COUNT|$TX_STARTED|$UPGRADED|$INSTALLED|$CMD\"; " +
            "  exit 0; " +
            "fi; " +
            "DL_FILES=$(find /home/hax/Downloads -maxdepth 2 -type f \\( -name \"*.crdownload\" -o -name \"*.part\" \\) 2>/dev/null | head -n 1); " +
            "if [ -n \"$DL_FILES\" ]; then " +
            "  FNAME=$(basename \"$DL_FILES\" | sed 's/\\.\\(crdownload\\|part\\)$//'); " +
            "  FSIZE=$(stat -c%s \"$DL_FILES\" 2>/dev/null || echo \"0\"); " +
            "  echo \"DOWNLOAD|$FNAME|$FSIZE\"; " +
            "  exit 0; " +
            "fi; " +
            "echo \"IDLE\""
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim()
                if (root.ipcActive) {
                    // IPC has top priority
                    return
                }

                if (line.startsWith("PACMAN|")) {
                    const parts = line.split("|")
                    const dbLck = parts[1] === "1"
                    const partCount = parseInt(parts[2]) || 0
                    const txStarted = parts[3] === "1"
                    const upgraded = parseInt(parts[4]) || 0
                    const installed = parseInt(parts[5]) || 0
                    const cmd = parts[6] || ""

                    root.source = "pacman"
                    root.active = true
                    root.completed = false

                    if (txStarted) {
                        const count = upgraded + installed
                        root.lastPacmanCount = count
                        if (count > root.estimatedPacmanTotal) {
                            root.estimatedPacmanTotal = count + 5
                        }
                        const pct = Math.max(0.15, Math.min(0.95, count / Math.max(1, root.estimatedPacmanTotal)))
                        root.progress = pct
                        root.indeterminate = false
                        root.title = "System Update"
                        root.detail = count > 0 ? `${count} pkgs updated` : "Installing..."
                    } else if (partCount > 0) {
                        root.title = "Downloading Packages"
                        root.detail = `${partCount} in transit`
                        root.progress = 0.35
                        root.indeterminate = true
                    } else {
                        root.title = "System Update"
                        root.detail = "Synchronizing / Preparing"
                        root.progress = 0.1
                        root.indeterminate = true
                    }
                } else if (line.startsWith("DOWNLOAD|")) {
                    const parts = line.split("|")
                    const filename = parts[1] || "file"
                    const bytes = parseInt(parts[2]) || 0
                    const mb = (bytes / (1024 * 1024)).toFixed(1)

                    root.source = "download"
                    root.active = true
                    root.completed = false
                    root.title = "Downloading"
                    root.detail = `${filename} (${mb} MB)`
                    root.progress = 0.5
                    root.indeterminate = true
                } else if (line === "IDLE") {
                    if (root.active && !root.completed && (root.source === "pacman" || root.source === "download")) {
                        // Finished pacman/download operation! Celebrate briefly then disappear
                        root.markCompleted("Update Complete", "System up to date")
                    } else if (!root.completed && root.source !== "ipc") {
                        // Idle and not completing: completely inactive!
                        root.resetState()
                    }
                }
            }
        }
    }
}
