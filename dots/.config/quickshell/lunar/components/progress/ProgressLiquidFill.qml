pragma ComponentBehavior: Bound

import QtQuick
import "../../theme"

Rectangle {
    id: root

    property bool active: false
    property bool completed: false
    property bool indeterminate: false
    property real progress: 0.0
    property real surfaceWidth: 100

    anchors.left: parent ? parent.left : undefined
    anchors.top: parent ? parent.top : undefined
    anchors.bottom: parent ? parent.bottom : undefined

    width: {
        if (!root.active) return 0
        if (root.completed) return root.surfaceWidth
        if (root.indeterminate) return root.surfaceWidth * 0.38
        return root.surfaceWidth * Math.max(0.04, Math.min(1.0, root.progress))
    }

    color: root.completed
        ? Qt.alpha(Theme.primary, 0.55)
        : Qt.alpha(Theme.primary, 0.38)

    Behavior on width {
        NumberAnimation {
            duration: 350
            easing.type: Easing.OutCubic
        }
    }

    Behavior on color {
        ColorAnimation { duration: 300 }
    }

    // Subtle gentle breath when indeterminate
    SequentialAnimation on opacity {
        running: root.active && root.indeterminate
        loops: Animation.Infinite
        NumberAnimation { from: 0.85; to: 1.00; duration: 800; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1.00; to: 0.85; duration: 800; easing.type: Easing.InOutSine }
    }
}
