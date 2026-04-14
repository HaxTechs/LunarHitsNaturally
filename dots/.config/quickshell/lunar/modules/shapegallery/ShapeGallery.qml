pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Scope {
    id: root

    readonly property var targetScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null

    Loader {
        active: root.targetScreen !== null
        sourceComponent: ShapeGalleryWindow {
            screenModel: root.targetScreen
        }
    }
}
