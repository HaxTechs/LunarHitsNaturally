import QtQuick

import "../theme"
import "shapes"

Item {
    id: root

    property string shapeKey: "pill"
    property color fillColor: Theme.surface
    property color borderColor: Theme.primary
    property real borderWidth: 1
    property real surfaceOpacity: 1
    property real shapeRotation: 0
    property bool preserveAspectRatio: false
    property real contentLeftPadding: 18
    property real contentRightPadding: 18
    property real contentTopPadding: 8
    property real contentBottomPadding: 8
    default property alias contentData: contentItem.data

    implicitWidth: Math.max(contentItem.implicitWidth + root.contentLeftPadding + root.contentRightPadding, 64)
    implicitHeight: Math.max(contentItem.implicitHeight + root.contentTopPadding + root.contentBottomPadding, 36)

    MaterialShape {
        anchors.fill: parent
        shapeKey: root.shapeKey
        fillColor: root.borderColor
        shapeRotation: root.shapeRotation
        preserveAspectRatio: root.preserveAspectRatio
        insetRatio: 0
    }

    MaterialShape {
        anchors.fill: parent
        anchors.margins: root.borderWidth
        shapeKey: root.shapeKey
        fillColor: Qt.alpha(root.fillColor, root.surfaceOpacity)
        shapeRotation: root.shapeRotation
        preserveAspectRatio: root.preserveAspectRatio
        insetRatio: 0
    }

    Item {
        id: contentItem
        anchors {
            fill: parent
            leftMargin: root.contentLeftPadding
            rightMargin: root.contentRightPadding
            topMargin: root.contentTopPadding
            bottomMargin: root.contentBottomPadding
        }
    }
}
