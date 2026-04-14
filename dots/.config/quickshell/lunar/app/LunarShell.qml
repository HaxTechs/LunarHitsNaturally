import QtQuick
import Quickshell
import Quickshell.Io

import "../core"
import "../modules/bar"
import "../modules/shapegallery"
import "../modules/testpanel"
import "../theme"

ShellRoot {
    id: root

    Component.onCompleted: {
        Quickshell.watchFiles = true
        ThemeLoader.reload()
    }

    Bar {}
    ShapeGallery {}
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

    IpcHandler {
        target: "lunar.shapes"

        function toggle(): void {
            ShapeGalleryState.toggle()
        }

        function open(): void {
            ShapeGalleryState.open()
        }

        function close(): void {
            ShapeGalleryState.close()
        }
    }
}
