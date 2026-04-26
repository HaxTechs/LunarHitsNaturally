import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

Item {
    id: root

    required property string iconName
    property color iconColor: "white"
    property bool colorize: true
    property int implicitSize: 18

    readonly property string symbolicIconName: root.iconName.endsWith("-symbolic")
        ? root.iconName
        : `${root.iconName}-symbolic`
    readonly property string plainIconName: root.iconName.endsWith("-symbolic")
        ? root.iconName.slice(0, -11)
        : root.iconName
    readonly property string resolvedIconName: Quickshell.hasThemeIcon(root.iconName)
        ? root.iconName
        : Quickshell.hasThemeIcon(root.symbolicIconName)
            ? root.symbolicIconName
            : Quickshell.hasThemeIcon(root.plainIconName)
                ? root.plainIconName
                : "image-missing"

    implicitWidth: implicitSize
    implicitHeight: implicitSize

    IconImage {
        id: iconImage
        anchors.fill: parent
        source: Quickshell.iconPath(root.resolvedIconName)
        opacity: root.colorize && root.resolvedIconName !== "image-missing" ? 0 : 1
        mipmap: true
        asynchronous: false
    }

    ColorOverlay {
        anchors.fill: iconImage
        source: iconImage
        color: root.iconColor
        visible: root.colorize && root.resolvedIconName !== "image-missing"
    }
}
