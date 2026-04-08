import QtQuick
import Quickshell
import Quickshell.Io

import "../core"
import "../modules/bar"
import "../modules/testpanel"
import "../theme"

ShellRoot {
    id: root

    Component.onCompleted: {
        Quickshell.watchFiles = true
        ThemeLoader.reload()
    }

    Bar {}
    TestPanel {}

    IpcHandler {
        target: "lunar.testpanel"

        function toggle(): void {
            TestPanelState.toggle()
        }

        function open(): void {
            TestPanelState.open()
        }

        function close(): void {
            TestPanelState.close()
        }
    }
}
