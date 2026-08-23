pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    signal requestClose()

    function close() {
        root.requestClose()
    }
}
