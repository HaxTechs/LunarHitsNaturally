pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property color primary: "#7fc8ff"
    property color primaryForeground: "#001b2e"
    property color primaryContainer: "#26415d"
    property color primaryContainerForeground: "#d6ebff"
    property color inversePrimary: "#38658b"
    property color primaryFixed: "#d6ebff"
    property color primaryFixedDim: "#a8d1ff"
    property color primaryFixedForeground: "#001b2e"
    property color primaryFixedVariantForeground: "#1f4d72"

    property color secondary: "#b6c4ff"
    property color secondaryForeground: "#202f61"
    property color secondaryContainer: "#364476"
    property color secondaryContainerForeground: "#dde1ff"
    property color secondaryFixed: "#dde1ff"
    property color secondaryFixedDim: "#bcc5ff"
    property color secondaryFixedForeground: "#0a1544"
    property color secondaryFixedVariantForeground: "#354375"

    property color tertiary: "#e0b7ff"
    property color tertiaryForeground: "#472464"
    property color tertiaryContainer: "#5f3b7d"
    property color tertiaryContainerForeground: "#f4daff"
    property color tertiaryFixed: "#f4daff"
    property color tertiaryFixedDim: "#e0b7ff"
    property color tertiaryFixedForeground: "#30114c"
    property color tertiaryFixedVariantForeground: "#5f3b7d"

    property color surface: "#171c24"
    property color surfaceForeground: "#e4e8f1"
    property color surfaceDim: "#10151c"
    property color surfaceBright: "#323741"
    property color surfaceContainerLowest: "#0b0f16"
    property color surfaceContainerLow: "#11161d"
    property color surfaceContainer: "#171c24"
    property color surfaceContainerHigh: "#20252e"
    property color surfaceContainerHighest: "#2a2f39"
    property color surfaceVariant: "#3c4452"
    property color surfaceVariantForeground: "#c0c7d4"
    property color inverseSurface: "#e4e8f1"
    property color inverseSurfaceForeground: "#2b3139"

    property color background: "#0d1118"
    property color backgroundForeground: "#f3f7ff"

    property color outline: "#384150"
    property color outlineVariant: "#586172"
    property color error: "#ffb4ab"
    property color errorForeground: "#690005"
    property color errorContainer: "#93000a"
    property color errorContainerForeground: "#ffdad6"
    property color shadow: "#000000"
    property color scrim: "#000000"
    property color sourceColor: "#7fc8ff"
    property color text: "#ffffff"

    property color surfaceRaised: surfaceContainerHigh
    property color navInactive: Qt.tint(surfaceContainer, '#aaffffff')
    property color wosdcolor: Qt.alpha(primaryContainer, 0.5)


    property color surfaceMuted: surfaceContainerLow
    property color outlineSoft: Qt.tint(outline, "#40ffffff")
    property color primarySoft: Qt.tint(primaryContainer, "#40ffffff")
}
