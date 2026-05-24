pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import "../../../components/clock"
import "../../../core"
import "../../../theme"

Item {
    id: root

    readonly property var clockOptions: ConfigStore.options.clock
    readonly property string timeFormat: root.clockOptions.use24Hour
        ? (root.clockOptions.showSeconds ? "HH:mm:ss" : "HH:mm")
        : (root.clockOptions.showSeconds ? "hh:mm:ss AP" : "hh:mm AP")
    readonly property string dateFormat: "ddd dd MMM"
    property string timeText: root.formattedTime()
    property string dateText: root.formattedDate()

    readonly property int surfacePaddingX: 6
    readonly property int surfacePaddingY: 3
    readonly property int surfaceRadius: Variables.radiusXl

    function formattedTime() {
        return Qt.formatDateTime(new Date(), root.timeFormat)
    }

    function formattedDate() {
        return Qt.formatDateTime(new Date(), root.dateFormat)
    }

    function refreshTexts() {
        root.timeText = root.formattedTime()
        root.dateText = root.formattedDate()
    }

    onTimeFormatChanged: root.refreshTexts()

    implicitWidth: contentRow.implicitWidth + (root.surfacePaddingX * 2)
    implicitHeight: contentRow.implicitHeight + (root.surfacePaddingY * 2)

    RectangularShadow {
        anchors.fill: surface
        radius: surface.radius
        blur: 5
        spread: 1
        offset: Qt.vector2d(0, 4)
        color: Qt.alpha(Theme.shadow, 0.28)
        cached: true
    }

    Rectangle {
        id: surface
        anchors.fill: parent
        radius: root.surfaceRadius
        color: Qt.alpha(Theme.secondaryContainer, 0.42)

    }

    RowLayout {
        id: contentRow
        anchors.fill: parent
        anchors.leftMargin: root.surfacePaddingX
        anchors.rightMargin: root.surfacePaddingX
        anchors.topMargin: root.surfacePaddingY
        anchors.bottomMargin: root.surfacePaddingY
        spacing: 8

        LunarCookieClock {
            Layout.alignment: Qt.AlignVCenter
            implicitSize: 20
            variant: "badge"
            showSecondHand: true
            shellColor: Qt.alpha(Theme.inversePrimary, 0.94)
            markerColor: Qt.alpha(Theme.primarySoft, 0.42)
            centerColor: Qt.alpha(Theme.primaryContainer, 0.9)
        }

        Text {
            text: root.timeText
            color: Theme.backgroundForeground
            font.pixelSize: 12
            font.weight: Font.DemiBold
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            text: root.dateText
            color: Theme.surfaceForeground
            opacity: 0.78
            font.pixelSize: 11
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.refreshTexts()
    }
}
