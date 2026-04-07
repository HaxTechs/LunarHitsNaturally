pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "."

PanelWindow {
    id: root

    required property var screenModel

    screen: screenModel
    color: "transparent"
    implicitHeight: content.implicitHeight + 6
    WlrLayershell.namespace: "quickshell:bar"

    anchors {
        top: true
        left: true
        right: true
    }

    BarContent {
        id: content

        anchors {
            fill: parent
            leftMargin: 8
            rightMargin: 8
            topMargin: 6
            bottomMargin: 3
        }

        screenName: root.screen?.name || "Unknown"
    }
}
