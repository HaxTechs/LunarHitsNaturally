pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    property var windowList: []
    property var windowByAddress: ({})
    property var activeWindow: null

    function parseJson(text, fallbackValue) {
        try {
            return JSON.parse(text)
        } catch (error) {
            console.warn(`HyprlandWindowState JSON parse failed: ${error}`)
            return fallbackValue
        }
    }

    function biggestWindowForWorkspace(workspaceId) {
        const windowsInWorkspace = root.windowList.filter(windowData => windowData.workspace?.id === workspaceId)
        return windowsInWorkspace.reduce((maxWindow, windowData) => {
            const maxArea = (maxWindow?.size?.[0] ?? 0) * (maxWindow?.size?.[1] ?? 0)
            const windowArea = (windowData?.size?.[0] ?? 0) * (windowData?.size?.[1] ?? 0)
            return windowArea > maxArea ? windowData : maxWindow
        }, null)
    }

    function updateAll() {
        clientsProc.running = true
        activeWindowProc.running = true
    }

    Component.onCompleted: root.updateAll()

    Timer {
        id: updateDebounce
        interval: 80
        repeat: false
        onTriggered: root.updateAll()
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (["openlayer", "closelayer", "screencast"].includes(event.name))
                return
            updateDebounce.restart()
        }
    }

    Process {
        id: clientsProc
        command: ["hyprctl", "clients", "-j"]

        stdout: StdioCollector {
            id: clientsCollector

            onStreamFinished: {
                root.windowList = root.parseJson(clientsCollector.text, [])

                const nextByAddress = {}
                for (let i = 0; i < root.windowList.length; i++) {
                    const windowData = root.windowList[i]
                    if (windowData?.address)
                        nextByAddress[windowData.address] = windowData
                }
                root.windowByAddress = nextByAddress
            }
        }
    }

    Process {
        id: activeWindowProc
        command: ["hyprctl", "activewindow", "-j"]

        stdout: StdioCollector {
            id: activeWindowCollector

            onStreamFinished: {
                const parsed = root.parseJson(activeWindowCollector.text, {})
                root.activeWindow = parsed && Object.keys(parsed).length > 0 ? parsed : null
            }
        }
    }
}
