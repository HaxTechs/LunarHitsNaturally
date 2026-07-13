pragma ComponentBehavior: Bound

import QtQuick

import "../../components/nav"
import "../../theme"

FocusScope {
    id: root

    property string placeholderText: "Add a note"
    property string expandedPlaceholder: "Type a quick note…"
    property alias text: input.text
    property bool disabled: false

    property real collapsedWidth: 150
    property real expandedWidth: 270
    property real collapsedHeight: 28
    property real expandedHeight: 40

    signal noteSubmitted(string text)
    signal cancelled()

    readonly property bool active: !root.disabled && (input.activeFocus || input.text.length > 0)

    implicitWidth: root.active ? root.expandedWidth : root.collapsedWidth
    implicitHeight: root.active ? root.expandedHeight : root.collapsedHeight

    scale: !root.active && tapArea.pressed ? 0.95 : (!root.active && tapArea.containsMouse ? 1.03 : 1.0)

    Behavior on scale {
        NumberAnimation { duration: 250; easing.type: Easing.OutBack; easing.overshoot: 2.0 }
    }
    Behavior on implicitWidth {
        NumberAnimation { duration: 450; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
    }
    Behavior on implicitHeight {
        NumberAnimation { duration: 450; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
    }

    function open() {
        input.forceActiveFocus()
    }

    function submit() {
        var value = input.text.trim()
        if (value.length > 0)
            root.noteSubmitted(value)
        input.text = ""
        input.focus = false
        root.focus = true
    }

    // ---- Background ----
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.disabled
            ? Qt.alpha(Theme.secondaryContainer, 0.3)
            : (root.active ? Qt.alpha(Theme.primary, 0.92) : Qt.alpha(Theme.secondaryContainer, 0.55))
        border.width: root.active ? 0 : 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.16)

        Behavior on color {
            ColorAnimation { duration: 320; easing.type: Easing.OutCubic }
        }
    }

    // ---- "+" icon, pinned left, always there, never moves ----
    Rectangle {
        id: badge
        anchors.left: parent.left
        anchors.leftMargin: root.active ? 8 : 16
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        height: 22
        radius: 11
        color: root.active ? "transparent" : "transparent"

        Behavior on color {
            ColorAnimation { duration: 320; easing.type: Easing.OutCubic }
        }

        ShellIcon {
            anchors.centerIn: parent
            iconName: "list-add-symbolic"
            implicitSize: 16
            iconColor: root.active ? Theme.primaryForeground : Theme.outline
            rotation: root.active ? 180 : 0
            
            Behavior on iconColor {
                ColorAnimation { duration: 320; easing.type: Easing.OutCubic }
            }
            Behavior on rotation {
                NumberAnimation { duration: 500; easing.type: Easing.OutBack; easing.overshoot: 1.5 }
            }
        }
    }

    Rectangle {
        anchors.left: badge.right
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 16
        radius: 1
        color: Qt.alpha(Theme.primaryForeground, 0.35)
        opacity: root.active ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }
    }

    // ---- Input field ----
    TextInput {
        id: input
        anchors.left: badge.right
        anchors.leftMargin: 18
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        enabled: !root.disabled
        color: Theme.primaryForeground
        font.pixelSize: 13
        clip: true
        selectByMouse: true
        renderType: Text.NativeRendering

        onAccepted: root.submit()

        Keys.onEscapePressed: event => {
            root.cancelled()
            input.text = ""
            input.focus = false
            root.focus = true
            event.accepted = true
        }
    }

    // ---- Placeholder ----
    Text {
        anchors.left: input.left
        anchors.right: input.right
        anchors.verticalCenter: input.verticalCenter
        visible: input.text.length === 0 && !input.preeditText
        text: root.active ? root.expandedPlaceholder : root.placeholderText
        color: root.active ? Qt.alpha(Theme.primaryForeground, 0.6) : Theme.secondaryContainerForeground
        font.pixelSize: 13
        renderType: Text.NativeRendering
        elide: Text.ElideRight
    }

    // ---- Tap to focus ----
    MouseArea {
        id: tapArea
        anchors.fill: parent
        enabled: !root.disabled && !root.active
        hoverEnabled: true
        onClicked: root.open()
    }
}
