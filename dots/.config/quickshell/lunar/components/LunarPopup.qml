pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../theme"
import "nav"
import "."

FocusScope {
    id: root

    // Content configuration
    property string title: ""
    property string description: ""
    property string icon: ""
    property color iconColor: "transparent"
    property color iconBackgroundColor: "transparent"

    // Prompt configuration
    // "default" | "input" | "password" | "custom"
    property string promptType: "default"
    property string inputText: ""
    property string inputPlaceholder: promptType === "password" ? "Enter password..." : "Type here..."
    property string errorMessage: ""
    property bool loading: false
    property string loadingText: ""

    // Actions list: array of { id, text, role, isDefault, icon, enabled }
    property var buttons: []

    // Sizing and layout
    property real dialogWidth: 420
    property bool inline: false
    property bool modal: true
    property bool closeOnEscape: true
    property bool closeOnOutsideClick: true
    property bool showCloseButton: false

    // Custom content slot
    default property alias contentData: customContentSlot.data

    // Signals
    signal accepted(string text, var action)
    signal rejected()
    signal actionClicked(string actionId, var action)
    signal opened()
    signal closed(string result)

    // Resolved action list
    readonly property var effectiveButtons: {
        if (root.buttons && root.buttons.length > 0) {
            return root.buttons
        }
        if (root.promptType === "password") {
            return [
                { id: "cancel", text: "Cancel", role: "cancel" },
                { id: "confirm", text: "Authenticate", role: "primary", isDefault: true }
            ]
        }
        if (root.promptType === "input") {
            return [
                { id: "cancel", text: "Cancel", role: "cancel" },
                { id: "confirm", text: "Confirm", role: "primary", isDefault: true }
            ]
        }
        return [
            { id: "ok", text: "OK", role: "primary", isDefault: true }
        ]
    }

    readonly property var defaultAction: {
        for (let b of effectiveButtons) {
            if (b.isDefault) return b
        }
        return effectiveButtons.length > 0 ? effectiveButtons[effectiveButtons.length - 1] : null
    }

    readonly property bool hasDestructiveAction: {
        for (let b of effectiveButtons) {
            if (b.role === "destructive") return true
        }
        return false
    }

    readonly property string resolvedIcon: {
        if (root.icon !== "") return root.icon
        if (root.hasDestructiveAction) return "dialog-warning-symbolic"
        if (root.promptType === "password") return "dialog-password-symbolic"
        if (root.promptType === "input") return "edit-symbolic"
        return "dialog-information-symbolic"
    }

    readonly property color resolvedIconColor: {
        if (root.iconColor !== "transparent" && root.iconColor !== "") return root.iconColor
        if (root.hasDestructiveAction) return Theme.error
        if (root.promptType === "password") return Theme.secondary
        return Theme.primary
    }

    readonly property color resolvedIconBgColor: {
        if (root.iconBackgroundColor !== "transparent" && root.iconBackgroundColor !== "") return root.iconBackgroundColor
        if (root.hasDestructiveAction) return Qt.alpha(Theme.errorContainer, 0.5)
        if (root.promptType === "password") return Qt.alpha(Theme.secondaryContainer, 0.5)
        return Qt.alpha(Theme.primaryContainer, 0.5)
    }

    // Geometry
    implicitWidth: root.inline ? (parent ? parent.width : dialogWidth) : dialogWidth
    implicitHeight: root.inline ? (parent ? parent.height : cardContainer.implicitHeight) : cardContainer.implicitHeight
    width: implicitWidth
    height: implicitHeight

    // Lifecycle methods
    function open() {
        if (exitAnim.running) exitAnim.stop()
        root.visible = true
        root.focus = true
        entranceAnim.restart()
        root.opened()

        // Automatic focus routing
        if (root.promptType === "input" || root.promptType === "password") {
            inputField.forceActiveFocus()
        } else {
            root.forceActiveFocus()
        }
    }

    function dismiss(result = "cancel") {
        if (exitAnim.running) return
        entranceAnim.stop()
        exitAnim.result = result
        exitAnim.restart()
    }

    function accept() {
        var act = root.defaultAction
        root.accepted(inputField.text, act)
        if (act && act.id) {
            root.actionClicked(act.id, act)
        }
        dismiss("accept")
    }

    function reject() {
        root.rejected()
        dismiss("cancel")
    }

    function handleButtonClick(action) {
        root.actionClicked(action.id || "", action)
        if (action.role === "cancel") {
            root.rejected()
            dismiss("cancel")
        } else {
            root.accepted(inputField.text, action)
            dismiss(action.id || "confirm")
        }
    }

    Keys.onPressed: event => {
        if (!root.visible) return

        if (event.key === Qt.Key_Escape) {
            if (root.closeOnEscape && !root.loading) {
                root.reject()
                event.accepted = true
            }
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (!root.loading) {
                root.accept()
                event.accepted = true
            }
        }
    }

    // Inline backdrop scrim (active only when inline: true && modal: true)
    Rectangle {
        id: inlineScrim
        visible: root.inline && root.modal
        anchors.fill: parent
        color: Qt.alpha(Theme.scrim, 0.6)
        opacity: cardContainer.opacity

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onClicked: {
                if (root.closeOnOutsideClick && !root.loading) {
                    root.reject()
                }
            }
        }
    }

    // Centered Dialog Card Container
    Rectangle {
        id: cardContainer
        width: Math.min(root.dialogWidth, parent ? (parent.width - 32) : root.dialogWidth)
        implicitHeight: cardCol.implicitHeight + 44
        height: implicitHeight
        radius: Variables.radiusPanelLarge
        color: Qt.alpha(Theme.surfaceContainer, 0.96)
        border.width: 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.22)

        anchors.centerIn: parent

        // Animation properties
        transformOrigin: Item.Center
        scale: 1.0
        opacity: 1.0
        y: (parent ? (parent.height - height) / 2 : 0)

        // Drop shadow illusion with layered border
        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: parent.radius + 1
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha(Theme.shadow, 0.4)
            z: -1
        }

        Column {
            id: cardCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 22
            spacing: 16

            // Header: Icon chip + Close button (optional)
            RowLayout {
                width: parent.width

                // Icon chip
                Rectangle {
                    visible: root.resolvedIcon !== ""
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 44
                    radius: 14
                    color: root.resolvedIconBgColor

                    Behavior on color { ColorAnimation { duration: 180 } }

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: root.resolvedIcon
                        iconColor: root.resolvedIconColor
                        implicitSize: 22
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                // Close (X) button
                Rectangle {
                    visible: root.showCloseButton
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: 14
                    color: closeMouse.containsMouse ? Qt.alpha(Theme.surfaceContainerHighest, 0.9) : "transparent"

                    Behavior on color { ColorAnimation { duration: 150 } }

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: "window-close-symbolic"
                        implicitSize: 14
                        iconColor: closeMouse.containsMouse ? Theme.primary : Qt.alpha(Theme.backgroundForeground, 0.6)
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!root.loading) root.reject()
                        }
                    }
                }
            }

            // Title & Description
            Column {
                width: parent.width
                spacing: 6

                Text {
                    width: parent.width
                    visible: root.title !== ""
                    text: root.title
                    color: Theme.backgroundForeground
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    wrapMode: Text.Wrap
                    renderType: Text.NativeRendering
                }

                Text {
                    width: parent.width
                    visible: root.description !== ""
                    text: root.description
                    color: Qt.alpha(Theme.backgroundForeground, 0.72)
                    font.pixelSize: 13
                    lineHeight: 1.25
                    wrapMode: Text.Wrap
                    renderType: Text.NativeRendering
                }
            }

            // Built-in Input Field (for prompt & password modes)
            LunarInput {
                id: inputField
                width: parent.width
                visible: root.promptType === "input" || root.promptType === "password"
                placeholderText: root.inputPlaceholder
                text: root.inputText
                isPassword: root.promptType === "password"
                leadingIcon: root.promptType === "password" ? "dialog-password-symbolic" : "edit-symbolic"
                errorMessage: root.errorMessage
                enabled: !root.loading

                onTextEdited: newText => root.inputText = newText
                onAccepted: root.accept()
                onRejected: root.reject()
            }

            // Custom Content Slot
            Item {
                id: customContentSlot
                width: parent.width
                implicitHeight: childrenRect.height
                height: implicitHeight
                visible: children.length > 0
            }

            // Loading status message
            Row {
                width: parent.width
                spacing: 8
                visible: root.loading && root.loadingText !== ""

                ShellIcon {
                    iconName: "process-working-symbolic"
                    iconColor: Theme.primary
                    implicitSize: 14
                    anchors.verticalCenter: parent.verticalCenter
                    RotationAnimation on rotation {
                        running: root.loading
                        loops: Animation.Infinite
                        from: 0
                        to: 360
                        duration: 900
                    }
                }

                Text {
                    text: root.loadingText
                    color: Theme.primary
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }

            // Action Buttons Bar
            RowLayout {
                width: parent.width
                spacing: 10

                Repeater {
                    model: root.effectiveButtons

                    delegate: LunarButton {
                        required property var modelData
                        required property int index

                        Layout.fillWidth: true
                        text: modelData.text || "OK"
                        role: modelData.role || "normal"
                        icon: modelData.icon || ""
                        enabled: !root.loading && (modelData.enabled !== undefined ? modelData.enabled : true)
                        loading: root.loading && !!modelData.isDefault
                        isDefault: !!modelData.isDefault

                        onClicked: root.handleButtonClick(modelData)
                    }
                }
            }
        }
    }

    // Entrance Animation
    ParallelAnimation {
        id: entranceAnim

        NumberAnimation {
            target: cardContainer
            property: "scale"
            from: 0.92
            to: 1.0
            duration: 240
            easing.type: Easing.OutBack
            easing.overshoot: 1.06
        }

        NumberAnimation {
            target: cardContainer
            property: "opacity"
            from: 0.0
            to: 1.0
            duration: 180
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: cardContainer
            property: "y"
            from: (parent ? (parent.height - cardContainer.height) / 2 : 0) - 16
            to: (parent ? (parent.height - cardContainer.height) / 2 : 0)
            duration: 240
            easing.type: Easing.OutCubic
        }
    }

    // Exit Animation
    ParallelAnimation {
        id: exitAnim
        property string result: "cancel"

        onFinished: {
            root.visible = false
            root.closed(exitAnim.result)
        }

        NumberAnimation {
            target: cardContainer
            property: "scale"
            to: 0.95
            duration: 170
            easing.type: Easing.InCubic
        }

        NumberAnimation {
            target: cardContainer
            property: "opacity"
            to: 0.0
            duration: 170
            easing.type: Easing.InCubic
        }
    }
}
