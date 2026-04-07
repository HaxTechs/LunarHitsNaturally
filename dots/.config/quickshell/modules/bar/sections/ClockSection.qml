pragma ComponentBehavior: Bound

import QtQuick

import "../../../components"
import "../../../theme"

InsetChip {
    id: root

    property string timeText: Qt.formatDateTime(new Date(), "ddd dd MMM  hh:mm")

    Text {
        text: root.timeText
        color: Theme.backgroundForeground
        font.pixelSize: 13
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.timeText = Qt.formatDateTime(new Date(), "ddd dd MMM  hh:mm")
    }
}
