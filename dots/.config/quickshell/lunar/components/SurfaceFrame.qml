import QtQuick
import Quickshell.Widgets

import "../theme"

WrapperRectangle {
    id: root

    property real padding: 2
    property real frameRadius: Variables.radiusPanel
    property real surfaceOpacity: 1

    margin: padding
    radius: frameRadius
    color: Qt.alpha(Theme.surface, surfaceOpacity)
    border.width: 1
    border.color: Theme.outlineSoft
}
