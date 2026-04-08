pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "../../core"
import "."

PanelWindow {
    id: root

    required property var screenModel
    readonly property var barOptions: ConfigStore.options.bar
    readonly property bool anchoredToTop: barOptions.position !== "bottom"

    screen: screenModel
    color: "transparent"
    implicitHeight: BarMetrics.height + (barOptions.verticalMargin * 2)
    WlrLayershell.namespace: "quickshell:bar"

    anchors {
        top: root.anchoredToTop
        bottom: !root.anchoredToTop
        left: true
        right: true
    }

    BarContent {
        id: content

        implicitHeight: BarMetrics.height
        anchors {
            fill: parent
            leftMargin: root.barOptions.horizontalMargin
            rightMargin: root.barOptions.horizontalMargin
            topMargin: root.barOptions.verticalMargin
            bottomMargin: root.barOptions.verticalMargin
        }

        frameRadius: root.barOptions.radius
        screenName: root.screen?.name || "Unknown"
        showScreenName: root.barOptions.showScreenName
        surfaceOpacity: root.barOptions.translucent ? 0.88 : 1
    }
}
