import Quickshell.Widgets

import "../theme"

WrapperRectangle {
    id: root

    property real paddingX: 12
    property real paddingY: 8

    leftMargin: paddingX
    rightMargin: paddingX
    topMargin: paddingY
    bottomMargin: paddingY
    radius: Variables.radiusXl
    color: Theme.surfaceMuted
    border.width: 1
    border.color: Theme.outlineSoft
}
