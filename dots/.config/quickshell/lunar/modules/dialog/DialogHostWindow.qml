pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "../.."
import "../../theme"
import "../../components"
import "../../core/dialog"

PanelWindow {
    id: root

    screen: LunarDialog.targetScreen ?? (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
    visible: LunarDialog.isOpen
    color: "transparent"
    exclusiveZone: 0

    WlrLayershell.namespace: "quickshell:dialog"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Fullscreen dimmed backdrop scrim
    Rectangle {
        id: scrim
        anchors.fill: parent
        color: Qt.alpha(Theme.scrim, 0.6)
        opacity: root.visible ? 1.0 : 0.0

        Behavior on opacity {
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: {
                if (dialogPopup.closeOnOutsideClick && !dialogPopup.loading) {
                    dialogPopup.reject()
                }
            }
        }
    }

    // Centered LunarPopup instance
    LunarPopup {
        id: dialogPopup
        anchors.centerIn: parent
        inline: false

        title: LunarDialog.config ? (LunarDialog.config.title || "") : ""
        description: LunarDialog.config ? (LunarDialog.config.description || "") : ""
        icon: LunarDialog.config ? (LunarDialog.config.icon || "") : ""
        iconColor: LunarDialog.config ? (LunarDialog.config.iconColor || "transparent") : "transparent"
        promptType: LunarDialog.config ? (LunarDialog.config.promptType || "default") : "default"
        inputPlaceholder: LunarDialog.config ? (LunarDialog.config.inputPlaceholder || "Type here...") : "Type here..."
        inputText: LunarDialog.config ? (LunarDialog.config.inputText || "") : ""
        errorMessage: LunarDialog.config ? (LunarDialog.config.errorMessage || "") : ""
        loading: LunarDialog.config ? !!LunarDialog.config.loading : false
        loadingText: LunarDialog.config ? (LunarDialog.config.loadingText || "") : ""
        buttons: LunarDialog.config ? (LunarDialog.config.buttons || []) : []
        closeOnEscape: LunarDialog.config ? (LunarDialog.config.closeOnEscape !== undefined ? LunarDialog.config.closeOnEscape : true) : true
        closeOnOutsideClick: LunarDialog.config ? (LunarDialog.config.closeOnOutsideClick !== undefined ? LunarDialog.config.closeOnOutsideClick : true) : true

        onAccepted: (text, action) => {
            LunarDialog.notifyAccepted(text, action)
        }

        onRejected: {
            LunarDialog.notifyRejected()
        }

        onClosed: result => {
            if (LunarDialog.isOpen) {
                LunarDialog.close()
            }
        }
    }

    Connections {
        target: LunarDialog

        function onRequestOpen() {
            dialogPopup.open()
        }

        function onRequestClose() {
            dialogPopup.dismiss("cancel")
        }
    }
}
