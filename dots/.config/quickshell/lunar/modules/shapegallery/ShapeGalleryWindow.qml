pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "../../core"

PanelWindow {
    id: root

    required property var screenModel

    screen: screenModel
    visible: ShapeGalleryState.visible
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:shape-gallery"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors {
        top: true
        right: true
        bottom: true
        left: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#70000000"
        visible: root.visible
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.visible
        onClicked: ShapeGalleryState.close()
    }

    Item {
        id: dialogContainer
        z: 1
        width: Math.min(root.width - 56, 980)
        height: Math.min(root.height - 56, 780)
        x: (root.width - width) / 2
        y: (root.height - height) / 2

        ShapeGalleryContent {
            anchors.fill: parent
        }

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                ShapeGalleryState.close()
                event.accepted = true
            }
        }
    }
}
