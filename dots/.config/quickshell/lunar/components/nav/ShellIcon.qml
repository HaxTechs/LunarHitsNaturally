import QtQuick
import org.kde.kirigami as Kirigami
import Quickshell

Item {
    id: root

    required property string iconName
    property color iconColor: "white"
    property bool colorize: true
    property int implicitSize: 24

    readonly property string symbolicIconName: root.iconName.endsWith("-symbolic")
        ? root.iconName
        : `${root.iconName}-symbolic`
    readonly property string plainIconName: root.iconName.endsWith("-symbolic")
        ? root.iconName.slice(0, -11)
        : root.iconName
    readonly property string symbolicIconPath: Quickshell.iconPath(root.symbolicIconName, true)
    readonly property string plainIconPath: Quickshell.iconPath(root.plainIconName, true)
    readonly property string directIconPath: Quickshell.iconPath(root.iconName, true)
    readonly property string resolvedIconPath: root.directIconPath !== ""
        ? root.directIconPath
        : root.symbolicIconPath !== ""
            ? root.symbolicIconPath
            : root.plainIconPath !== ""
                ? root.plainIconPath
                : Quickshell.iconPath("image-missing")

    implicitWidth: implicitSize
    implicitHeight: implicitSize

    Kirigami.Icon {
        id: iconImage
        anchors.fill: parent
        source: root.resolvedIconPath
        isMask: root.colorize
        color: root.colorize ? root.iconColor : "transparent"
        roundToIconSize: false
        smooth: true
        animated: false
    }
}
