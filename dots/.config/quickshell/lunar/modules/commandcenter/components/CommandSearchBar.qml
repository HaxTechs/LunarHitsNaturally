pragma ComponentBehavior: Bound

import QtQuick

import "../../../core"
import "../../../theme"
import "../../../components/nav"

FocusScope {
    id: root

    required property string placeholderText

    readonly property bool expanded: CommandCenterState.searchActive || CommandCenterState.searchQuery.length > 0 || input.activeFocus
    readonly property real collapsedWidth: 250
    readonly property real expandedWidth: Math.min(560, parent ? parent.width - 80 : 560)

    implicitWidth: expanded ? expandedWidth : collapsedWidth
    implicitHeight: 42

    onExpandedChanged: {
        if (expanded)
            input.forceActiveFocus()
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 240
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Theme.surfaceContainerHigh, 0.92)
        border.width: 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.24)
    }

    ShellIcon {
        id: searchIcon
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        iconName: "search"
        iconColor: Qt.alpha(Theme.backgroundForeground, 0.92)
        implicitSize: 18
    }

    Rectangle {
        width: 1
        height: 16
        radius: 1
        color: Qt.alpha(Theme.outlineVariant, 0.75)
        anchors.left: searchIcon.right
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
    }

    TextInput {
        id: input
        anchors.left: searchIcon.right
        anchors.leftMargin: 24
        anchors.right: clearButton.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        color: Theme.backgroundForeground
        selectedTextColor: Theme.primaryForeground
        selectionColor: Qt.alpha(Theme.primary, 0.42)
        font.pixelSize: 14
        renderType: Text.NativeRendering
        text: CommandCenterState.searchQuery

        onTextEdited: CommandCenterState.setSearchQuery(text)
        onActiveFocusChanged: {
            if (activeFocus)
                CommandCenterState.activateSearch()
            else
                CommandCenterState.deactivateSearch()
        }

        Component.onCompleted: cursorPosition = text.length
    }

    Text {
        anchors.left: input.left
        anchors.right: input.right
        anchors.verticalCenter: input.verticalCenter
        visible: input.text.length === 0 && !input.preeditText
        text: root.placeholderText
        color: Qt.alpha(Theme.surfaceVariantForeground, 0.76)
        font.pixelSize: 14
        renderType: Text.NativeRendering
        elide: Text.ElideRight
    }

    Item {
        id: clearButton
        width: 28
        height: 28
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        visible: CommandCenterState.searchQuery.length > 0
        opacity: visible ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 150
                easing.type: Easing.OutCubic
            }
        }

        ShellIcon {
            anchors.centerIn: parent
            iconName: "close"
            iconColor: Qt.alpha(Theme.backgroundForeground, 0.88)
            implicitSize: 16
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                CommandCenterState.clearSearch()
                input.text = ""
                input.forceActiveFocus()
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        propagateComposedEvents: true
        onPressed: mouse => {
            CommandCenterState.activateSearch()
            input.forceActiveFocus()
            mouse.accepted = false
        }
    }
}
