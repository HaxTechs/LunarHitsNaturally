pragma ComponentBehavior: Bound

import QtQuick

import "../../../components"
import "../../../core"
import "../../../theme"

InsetChip {
    id: root

    readonly property var clockOptions: ConfigStore.options.clock
    readonly property string clockFormat: root.clockOptions.use24Hour
        ? (root.clockOptions.showSeconds ? "ddd dd MMM  HH:mm:ss" : "ddd dd MMM  HH:mm")
        : (root.clockOptions.showSeconds ? "ddd dd MMM  hh:mm:ss AP" : "ddd dd MMM  hh:mm")
    property string timeText: root.formattedNow()

    function formattedNow() {
        return Qt.formatDateTime(new Date(), root.clockFormat)
    }

    onClockFormatChanged: root.timeText = root.formattedNow()

    Text {
        text: root.timeText
        color: Theme.backgroundForeground
        font.pixelSize: 13
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.timeText = root.formattedNow()
    }
}
