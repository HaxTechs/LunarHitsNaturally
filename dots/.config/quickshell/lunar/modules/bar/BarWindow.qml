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
    readonly property real barSurfaceOpacity: Math.max(0.35, Math.min(1, Number((barOptions.opacity ?? 72)) / 100))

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

        shapeKey: root.barOptions.shape || "slanted"
        surfaceOpacity: root.barOptions.translucent ? root.barSurfaceOpacity : 0.96
    }
}
