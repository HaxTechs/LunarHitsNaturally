pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property color primary: "#7fc8ff"
    property color primaryForeground: "#001b2e"
    property color secondary: "#b6c4ff"
    property color surface: "#171c24"
    property color surfaceForeground: "#e4e8f1"
    property color background: "#0d1118"
    property color backgroundForeground: "#f3f7ff"
    property color outline: "#384150"
    property color error: "#ffb4ab"
    property color text: "#ffffff"

    property color surfaceRaised: Qt.tint(surface, "#14ffffff")
    property color navInactive: Qt.tint(surface, '#aaffffff')

    property color surfaceMuted: Qt.tint(background, "#0affffff")
    property color outlineSoft: Qt.tint(outline, "#40ffffff")
    property color primarySoft: Qt.tint(primary, "#40ffffff")
}
