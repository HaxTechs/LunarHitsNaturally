pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../components/shapes"
import "../../../theme"

Item {
    id: root

    required property string title
    property string subtitle: ""
    default property alias content: contentColumn.data
    readonly property list<string> headerShapes: [
        "circle",
        "arch",
        "fan",
        "pill",
        "ghostish",
        "arrow",
        "cookie4",
        "clover4",
        "pixelcircle",
        "gem"
    ]
    readonly property string headerShape: {
        let hash = 0
        for (let i = 0; i < root.title.length; i++)
            hash = ((hash * 31) + root.title.charCodeAt(i)) >>> 0
        return root.headerShapes[hash % root.headerShapes.length]
    }

    function syncRowPositions() {
        const rows = []

        for (let i = 0; i < contentColumn.children.length; i++) {
            const child = contentColumn.children[i]
            if (child && child.settingsRowItem && child.visible)
                rows.push(child)
        }

        for (let i = 0; i < rows.length; i++) {
            if (rows.length === 1)
                rows[i].rowPosition = "single"
            else if (i === 0)
                rows[i].rowPosition = "first"
            else if (i === rows.length - 1)
                rows[i].rowPosition = "last"
            else
                rows[i].rowPosition = "middle"
        }
    }

    Layout.fillWidth: true
    implicitHeight: groupColumn.implicitHeight
    Component.onCompleted: Qt.callLater(root.syncRowPositions)

    ColumnLayout {
        id: groupColumn
        anchors.fill: parent
        anchors.leftMargin: 0
        anchors.rightMargin: 0
        anchors.topMargin: 0
        anchors.bottomMargin: 0
        spacing: Variables.spaceMd

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            RowLayout {
                spacing: 8

                MaterialShape {
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: 15
                    implicitHeight: 15
                    shapeKey: root.headerShape
                    fillColor: Qt.alpha(Theme.primarySoft, 0.92)
                    insetRatio: 0.14
                }

                Text {
                    text: root.title
                    color: Qt.alpha(Theme.primarySoft, 0.88)
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                }
            }

            // Text {
            //     visible: root.subtitle.length > 0
            //     text: root.subtitle
            //     color: Theme.surfaceForeground
            //     opacity: 0.72
            //     font.pixelSize: 12
            //     wrapMode: Text.Wrap
            //     renderType: Text.NativeRendering
            // }
        }

        ColumnLayout {
            id: contentColumn
            Layout.fillWidth: true
            spacing: Variables.settingsRowSpacing
            onChildrenChanged: Qt.callLater(root.syncRowPositions)
        }
    }
}
