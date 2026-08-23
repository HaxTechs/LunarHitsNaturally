pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool superDown: false

    function setSuperDown(isDown) {
        root.superDown = !!isDown
    }
}
