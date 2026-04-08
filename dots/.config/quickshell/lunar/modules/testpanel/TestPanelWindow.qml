pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "../../core"
import "../bar"
import "."

PanelWindow {
    id: root

    required property var screenModel

    readonly property var barOptions: ConfigStore.options.bar
    readonly property bool anchoredToTop: barOptions.position !== "bottom"

    screen: screenModel
    visible: TestPanelState.visible
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:testpanel"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    implicitWidth: content.implicitWidth + (barOptions.horizontalMargin * 2)
    implicitHeight: content.implicitHeight + (barOptions.verticalMargin * 2) + BarMetrics.height + 8

    anchors {
        top: root.anchoredToTop
        bottom: !root.anchoredToTop
        right: true
    }

    TestPanelContent {
        id: content

        width: implicitWidth
        height: implicitHeight
        x: root.width - width - root.barOptions.horizontalMargin
        y: root.anchoredToTop
            ? (root.barOptions.verticalMargin + BarMetrics.height + 8)
            : (root.height - height - root.barOptions.verticalMargin - BarMetrics.height - 8)
    }
}
