pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // ─── Public Metrics ─────────────────────────────────────────────────────────
    property real cpuUsage: 0.0
    readonly property string cpuUsageString: Math.round(cpuUsage) + "%"

    property var cpuCores: []
    property int cpuCoreCount: 4

    property real cpuTemp: 0.0
    readonly property string cpuTempString: cpuTemp > 0 ? `${Math.round(cpuTemp)}°C` : ""

    property string cpuModel: "Processor"

    property real ramUsage: 0.0
    readonly property string ramUsageString: Math.round(ramUsage) + "%"
    property real ramUsedBytes: 0
    property real ramTotalBytes: 0
    property string ramUsedGb: "0.0 GB"
    property string ramTotalGb: "0.0 GB"

    property real swapUsage: 0.0
    readonly property string swapUsageString: Math.round(swapUsage) + "%"
    property string swapUsedGb: "0.0 GB"
    property string swapTotalGb: "0.0 GB"

    property var topProcesses: []

    // ─── State Control ──────────────────────────────────────────────────────────
    // When popup is open, we poll faster (1000ms) and query top processes.
    // When collapsed, we poll at a relaxed 2000ms with ZERO process spawning.
    property bool monitorExpanded: false
    onMonitorExpandedChanged: {
        if (monitorExpanded) {
            sampleTimer.interval = 1000
            if (!topProc.running) topProc.running = true
        } else {
            sampleTimer.interval = 2000
        }
    }

    // ─── Internal Tracking ──────────────────────────────────────────────────────
    property real _prevCpuTotal: 0
    property real _prevCpuIdle: 0
    property var _prevCoreTotals: []
    property var _prevCoreIdles: []

    // ─── 1. Asynchronous Kernel CPU Stats (/proc/stat) ──────────────────────────
    FileView {
        id: fileStat
        path: "/proc/stat"
        onLoaded: {
            const raw = text()
            if (!raw) return
            const lines = raw.split("\n")

            // Overall CPU (Line 0)
            const first = lines[0]
            if (first && first.startsWith("cpu ")) {
                const parts = first.trim().split(/\s+/).slice(1).map(Number)
                if (parts.length >= 4) {
                    const user = parts[0] || 0
                    const nice = parts[1] || 0
                    const sys = parts[2] || 0
                    const idle = parts[3] || 0
                    const iowait = parts[4] || 0
                    const irq = parts[5] || 0
                    const softirq = parts[6] || 0
                    const steal = parts[7] || 0

                    const total = user + nice + sys + idle + iowait + irq + softirq + steal
                    const idleTotal = idle + iowait

                    if (root._prevCpuTotal > 0) {
                        const dTotal = total - root._prevCpuTotal
                        const dIdle = idleTotal - root._prevCpuIdle
                        if (dTotal > 0) {
                            root.cpuUsage = Math.max(0, Math.min(100, ((dTotal - dIdle) / dTotal) * 100))
                        }
                    }
                    root._prevCpuTotal = total
                    root._prevCpuIdle = idleTotal
                }
            }

            // Per Core (cpu0, cpu1, ...)
            const nextCores = []
            for (let i = 1; i < lines.length; i++) {
                const line = lines[i]
                if (!line || !line.startsWith("cpu") || line.startsWith("cpu ")) break
                const parts = line.trim().split(/\s+/).slice(1).map(Number)
                const cIdx = i - 1
                const total = parts.reduce((a, b) => a + b, 0)
                const idle = (parts[3] || 0) + (parts[4] || 0)

                if (root._prevCoreTotals[cIdx] !== undefined) {
                    const dTotal = total - root._prevCoreTotals[cIdx]
                    const dIdle = idle - root._prevCoreIdles[cIdx]
                    const usage = dTotal > 0 ? Math.max(0, Math.min(100, ((dTotal - dIdle) / dTotal) * 100)) : 0
                    nextCores.push(Math.round(usage))
                } else {
                    nextCores.push(0)
                }
                root._prevCoreTotals[cIdx] = total
                root._prevCoreIdles[cIdx] = idle
            }
            if (nextCores.length > 0) {
                root.cpuCores = nextCores
                root.cpuCoreCount = nextCores.length
            }
        }
    }

    // ─── 2. Asynchronous Kernel Memory Stats (/proc/meminfo) ────────────────────
    FileView {
        id: fileMeminfo
        path: "/proc/meminfo"
        onLoaded: {
            const raw = text()
            if (!raw) return
            const lines = raw.split("\n")
            var mTot = 0, mAvail = 0, sTot = 0, sFree = 0
            for (let i = 0; i < lines.length; i++) {
                const l = lines[i]
                if (l.startsWith("MemTotal:")) mTot = parseInt(l.split(/\s+/)[1], 10)
                else if (l.startsWith("MemAvailable:")) mAvail = parseInt(l.split(/\s+/)[1], 10)
                else if (l.startsWith("SwapTotal:")) sTot = parseInt(l.split(/\s+/)[1], 10)
                else if (l.startsWith("SwapFree:")) sFree = parseInt(l.split(/\s+/)[1], 10)
            }
            if (mTot > 0) {
                const used = mTot - mAvail
                root.ramUsage = Math.max(0, Math.min(100, (used / mTot) * 100))
                root.ramUsedBytes = used * 1024
                root.ramTotalBytes = mTot * 1024
                root.ramUsedGb = (used / (1024 * 1024)).toFixed(1) + " GB"
                root.ramTotalGb = (mTot / (1024 * 1024)).toFixed(1) + " GB"
            }
            if (sTot > 0) {
                const sUsed = sTot - sFree
                root.swapUsage = Math.max(0, Math.min(100, (sUsed / sTot) * 100))
                root.swapUsedGb = (sUsed / (1024 * 1024)).toFixed(1) + " GB"
                root.swapTotalGb = (sTot / (1024 * 1024)).toFixed(1) + " GB"
            }
        }
    }

    // ─── 3. CPU Temperature Sensor ──────────────────────────────────────────────
    FileView {
        id: fileTemp
        path: "/sys/class/thermal/thermal_zone0/temp"
        onLoaded: {
            const raw = text()
            if (!raw) return
            const milli = parseInt(raw.trim(), 10)
            if (!isNaN(milli) && milli > 0) {
                root.cpuTemp = milli / 1000.0
            }
        }
    }

    // ─── 4. CPU Hardware Model (/proc/cpuinfo) — One-time on boot ───────────────
    FileView {
        id: fileCpuInfo
        path: "/proc/cpuinfo"
        onLoaded: {
            const raw = text()
            if (!raw) return
            const lines = raw.split("\n")
            for (let i = 0; i < lines.length; i++) {
                const l = lines[i]
                if (l.startsWith("model name")) {
                    const name = l.split(":")[1] || ""
                    const clean = name.replace(/\(R\)|\(TM\)|CPU|@.*$/gi, "").replace(/\s+/g, " ").trim()
                    if (clean.length > 0) {
                        root.cpuModel = clean
                        break
                    }
                }
            }
        }
    }

    // ─── 5. Top Resource Processes (Only active while expanded) ─────────────────
    Process {
        id: topProc
        command: ["bash", "-c", "ps -eo %cpu,%mem,comm --sort=-%cpu --no-headers 2>/dev/null | head -n 8"]
        stdout: StdioCollector {
            id: topCollector
            onStreamFinished: {
                const raw = topCollector.text || ""
                const lines = raw.trim().split("\n")
                const list = []
                for (let i = 0; i < lines.length; i++) {
                    const l = lines[i].trim()
                    if (!l) continue
                    const parts = l.split(/\s+/)
                    if (parts.length >= 3) {
                        const name = parts.slice(2).join(" ")
                        if (name === "ps" || name === "head" || name === "bash") continue
                        list.push({
                            "cpu": Math.round(parseFloat(parts[0]) || 0),
                            "mem": Math.round(parseFloat(parts[1]) || 0),
                            "name": name
                        })
                        if (list.length >= 3) break
                    }
                }
                root.topProcesses = list
            }
        }
    }

    // ─── 6. Launch External Task Manager (btop) ─────────────────────────────────
    Process {
        id: launchProc
    }

    function launchTaskManager() {
        launchProc.command = ["bash", "-c", "kitty --title 'Lunar System Monitor' -e btop 2>/dev/null || btop 2>/dev/null &"]
        launchProc.running = true
    }

    // ─── 7. Main Sampling Loop ──────────────────────────────────────────────────
    Timer {
        id: sampleTimer
        interval: root.monitorExpanded ? 1000 : 2000
        repeat: true
        running: true
        onTriggered: {
            fileStat.reload()
            fileMeminfo.reload()
            fileTemp.reload()

            if (root.monitorExpanded && !topProc.running) {
                topProc.running = true
            }
        }
    }
}
