import QtQuick
import Quickshell

import "../modules/bar"
import "../theme"

ShellRoot {
    id: root

    Component.onCompleted: {
        Quickshell.watchFiles = true
        ThemeLoader.reload()
    }

    Bar {}
}
