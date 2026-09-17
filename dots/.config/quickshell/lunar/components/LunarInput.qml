pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../theme"
import "nav"

FocusScope {
    id: root

    property alias text: textInput.text
    property string placeholderText: "Type here..."
    property bool isPassword: false
    property string leadingIcon: ""
    property string errorMessage: ""
    property bool enabled: true
    property real inputHeight: 40

    property bool revealPassword: false

    signal accepted(string text)
    signal rejected()
    signal textEdited(string text)

    implicitWidth: 320
    implicitHeight: mainCol.implicitHeight
    height: implicitHeight

    function forceActiveFocus() {
        textInput.forceActiveFocus()
    }

    Column {
        id: mainCol
        width: parent.width
        spacing: 6

        // Input capsule
        Rectangle {
            id: capsule
            width: parent.width
            height: root.inputHeight
            radius: height / 2
            color: root.enabled
                ? Qt.alpha(Theme.surfaceContainerHighest, textInput.activeFocus ? 0.85 : 0.6)
                : Qt.alpha(Theme.surfaceContainerHighest, 0.3)

            border.width: textInput.activeFocus ? 2 : 1
            border.color: root.errorMessage !== ""
                ? Theme.error
                : (textInput.activeFocus ? Theme.primary : Qt.alpha(Theme.outlineSoft, 0.2))

            Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onClicked: textInput.forceActiveFocus()
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 12
                spacing: 10

                // Leading icon (optional)
                ShellIcon {
                    visible: root.leadingIcon !== ""
                    iconName: root.leadingIcon
                    implicitSize: 16
                    iconColor: textInput.activeFocus ? Theme.primary : Qt.alpha(Theme.backgroundForeground, 0.6)
                    Layout.alignment: Qt.AlignVCenter
                }

                // Input area with placeholder
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        visible: textInput.text.length === 0
                        text: root.placeholderText
                        color: Qt.alpha(Theme.backgroundForeground, 0.42)
                        font.pixelSize: 13
                        renderType: Text.NativeRendering
                    }

                    TextInput {
                        id: textInput
                        anchors.fill: parent
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        focus: true
                        enabled: root.enabled
                        echoMode: (root.isPassword && !root.revealPassword) ? TextInput.Password : TextInput.Normal
                        passwordCharacter: "•"
                        color: Theme.backgroundForeground
                        selectedTextColor: Theme.primaryForeground
                        selectionColor: Qt.alpha(Theme.primary, 0.42)
                        font.pixelSize: 13
                        renderType: Text.NativeRendering

                        onTextEdited: root.textEdited(text)
                        onAccepted: root.accepted(text)

                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Escape) {
                                root.rejected()
                                event.accepted = true
                            }
                        }
                    }
                }

                // Password toggle icon button
                Rectangle {
                    visible: root.isPassword
                    Layout.preferredWidth: 26
                    Layout.preferredHeight: 26
                    radius: 13
                    color: eyeMouse.containsMouse ? Qt.alpha(Theme.primaryContainer, 0.4) : "transparent"
                    Layout.alignment: Qt.AlignVCenter

                    Behavior on color { ColorAnimation { duration: 150 } }

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: root.revealPassword ? "view-hidden-symbolic" : "view-visible-symbolic"
                        implicitSize: 14
                        iconColor: eyeMouse.containsMouse ? Theme.primary : Qt.alpha(Theme.backgroundForeground, 0.6)
                    }

                    MouseArea {
                        id: eyeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.revealPassword = !root.revealPassword
                    }
                }

                // Clear button (if not password and has text)
                Rectangle {
                    visible: !root.isPassword && textInput.text.length > 0
                    Layout.preferredWidth: 22
                    Layout.preferredHeight: 22
                    radius: 11
                    color: clearMouse.containsMouse ? Qt.alpha(Theme.surfaceContainerHighest, 0.9) : "transparent"
                    Layout.alignment: Qt.AlignVCenter

                    Behavior on color { ColorAnimation { duration: 150 } }

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: "edit-clear-symbolic"
                        implicitSize: 12
                        iconColor: clearMouse.containsMouse ? Theme.primary : Qt.alpha(Theme.backgroundForeground, 0.6)
                    }

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            textInput.text = ""
                            textInput.forceActiveFocus()
                        }
                    }
                }
            }
        }

        // Error message text
        Text {
            id: errorText
            visible: root.errorMessage !== ""
            text: root.errorMessage
            color: Theme.error
            font.pixelSize: 11
            font.weight: Font.DemiBold
            renderType: Text.NativeRendering
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.right: parent.right
            wrapMode: Text.Wrap
        }
    }
}
