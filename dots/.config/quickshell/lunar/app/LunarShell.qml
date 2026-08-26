import QtQuick
import Quickshell
import Quickshell.Io

import ".."
import "../modules/bar"
import "../modules/clocklab"
import "../modules/commandcenter"
import "../modules/desktopcontext"
import "../modules/shapegallery"
import "../modules/testpanel"
import "../modules/wosd"
import "../modules/notifications"
import "../theme"

ShellRoot {
    id: root

    Component.onCompleted: {
        Quickshell.watchFiles = true
        ThemeLoader.reload()
    }

    Bar {}
    ClockLab {}
    CommandCenter {}
    DesktopContext {}
    ShapeGallery {}
    TestPanel {}
    Wosd {}
    NotificationPopupLayer {}

    IpcHandler {
        target: "lunar.clock-lab"

        function toggle(): void {
            ClockLabState.toggle()
        }

        function open(): void {
            ClockLabState.open()
        }

        function close(): void {
            ClockLabState.close()
        }
    }

    IpcHandler {
        target: "lunar.command-center"

        function toggle(): void {
            CommandCenterState.toggle()
        }

        function open(): void {
            CommandCenterState.open()
        }

        function close(): void {
            CommandCenterState.close()
        }
    }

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

    IpcHandler {
        target: "lunar.workspace-numbers"

        function down(): void {
            WorkspaceUiState.setSuperDown(true)
        }

        function up(): void {
            WorkspaceUiState.setSuperDown(false)
        }
    }

    IpcHandler {
        target: "lunar.bar"

        function toggleAutoHide(): void {
            ConfigStore.toggleBarAutoHide()
        }

        function setAutoHide(value: bool): void {
            ConfigStore.setBarAutoHide(value)
        }

        function enableAutoHide(): void {
            ConfigStore.setBarAutoHide(true)
        }

        function disableAutoHide(): void {
            ConfigStore.setBarAutoHide(false)
        }
    }
}
