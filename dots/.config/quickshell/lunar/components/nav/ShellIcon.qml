pragma ComponentBehavior: Bound

import QtQuick
import ".."

LunarIcon {
    id: root

    // Defaults matching legacy ShellIcon
    color: "white"
    size: 24
    property alias fill: root.fill
}
