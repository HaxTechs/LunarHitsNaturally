pragma ComponentBehavior: Bound

import QtQuick

import "../../../core"
import "../../../theme"
import "../../../components/nav"

FocusScope {
    id: root

    required property string placeholderText
    signal searchAccepted()
    signal navigateRequested(string direction)

    readonly property bool expanded: CommandCenterState.searchActive || CommandCenterState.searchQuery.length > 0 || input.activeFocus
    readonly property real collapsedWidth: 300
    readonly property real expandedWidth: Math.min(360, parent ? parent.width - 80 : 360)

    implicitWidth: expanded ? expandedWidth : collapsedWidth
    implicitHeight: expanded ? 45 : 35

    function collapseSearch(clearQuery = false) {
        if (clearQuery) {
            CommandCenterState.clearSearch()
        } else {
            CommandCenterState.deactivateSearch()
        }

        input.focus = false
        root.focus = true
    }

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

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 240
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(expanded ? Theme.primarySoft : Theme.surfaceContainer, 0.9)
        Behavior on color {
                ColorAnimation {
                    duration: 500 
                    easing.type: Easing.OutCubic
                }
            }        
        border.width: 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.16)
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
        onAccepted: root.searchAccepted()
        onActiveFocusChanged: {
            if (activeFocus)
                CommandCenterState.activateSearch()
            else
                CommandCenterState.deactivateSearch()
        }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Up) {
                root.navigateRequested("up")
                event.accepted = true
            } else if (event.key === Qt.Key_Down) {
                root.navigateRequested("down")
                event.accepted = true
            } else if (event.key === Qt.Key_Left && input.cursorPosition === 0) {
                root.navigateRequested("left")
                event.accepted = true
            } else if (event.key === Qt.Key_Right && input.cursorPosition === input.text.length) {
                root.navigateRequested("right")
                event.accepted = true
            }
        }
        Keys.onEscapePressed: event => {
            root.collapseSearch(input.text.length > 0)
            event.accepted = true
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

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: Qt.alpha(Theme.errorContainer, 0.56)
        }

        ShellIcon {
            anchors.centerIn: parent
            iconName: "close"
            iconColor: Theme.errorContainerForeground
            implicitSize: 16
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.collapseSearch(true)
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
