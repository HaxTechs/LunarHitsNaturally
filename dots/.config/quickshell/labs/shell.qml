//@ pragma UseQApplication
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "components/liquid"

ShellRoot {
    id: shell

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: root
            required property var modelData

            screen:        modelData
            color:         "transparent"
            exclusiveZone: 0
            WlrLayershell.namespace:     "quickshell:liquidbar"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            
            anchors { top: true; bottom: true; left: true; right: true }

            // ── The Main Bar ──────────────────────────────────────────────────
            Rectangle {
                id: mainBar
                width: 400
                height: 48
                y: 12
                anchors.horizontalCenter: parent.horizontalCenter
                radius: height / 2
                color: Qt.rgba(0.13, 0.14, 0.19, 0.82)

                Row {
                    anchors.centerIn: parent
                    spacing: 40 

                    // Button 1: Left Menu
                    Rectangle {
                        id: leftButton
                        width: 32; height: 32; radius: 16
                        color: Qt.rgba(1, 1, 1, 0.1)

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                // Grab exact screen coordinates at the moment of the click
                                let pos = leftButton.mapToItem(null, 0, 0)
                                leftMenuPopup.anchorScreenX = pos.x
                                leftMenuPopup.anchorScreenY = pos.y
                                
                                leftMenuPopup.toggle()
                                rightMenuPopup.close()
                            }
                        }
                        Text { anchors.centerIn: parent; text: "1"; color: "white" }
                    }

                    // Button 2: Center Menu (Reserved for later)
                    Rectangle {
                        id: centerButton
                        width: 32; height: 32; radius: 16
                        color: Qt.rgba(1, 1, 1, 0.1)

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                // Add center popup logic here
                            }
                        }
                        Text { anchors.centerIn: parent; text: "2"; color: "white" }
                    }

                    // Button 3: Right Menu
                    Rectangle {
                        id: rightButton
                        width: 32; height: 32; radius: 16
                        color: Qt.rgba(1, 1, 1, 0.1)

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                // Grab exact screen coordinates at the moment of the click
                                let pos = rightButton.mapToItem(null, 0, 0)
                                rightMenuPopup.anchorScreenX = pos.x
                                rightMenuPopup.anchorScreenY = pos.y

                                rightMenuPopup.toggle()
                                leftMenuPopup.close()
                            }
                        }
                        Text { anchors.centerIn: parent; text: "3"; color: "white" }
                    }
                }
            }

            // ── Popup 1: Attached to the Left Button ──────────────────────────
            LiquidPopup {
                id: leftMenuPopup
                screenModel: root.screenModel
                direction: "bottom"
                
                // X and Y are now injected dynamically by the click event!
                anchorW: leftButton.width
                anchorH: leftButton.height
                anchorRadius: leftButton.radius

                popupWidth: 280
                popupHeight: 320
                liquidColor: Qt.rgba(0.13, 0.14, 0.19, 0.82)

                popupContent: Component {
                    Rectangle {
                        anchors.fill: parent; color: "transparent"
                        Text { anchors.centerIn: parent; text: "Left Menu"; color: "white" }
                    }
                }
            }

            // ── Popup 2: Attached to the Right Button ─────────────────────────
            LiquidPopup {
                id: rightMenuPopup
                screenModel: root.screenModel
                direction: "bottom"
                
                // X and Y are now injected dynamically by the click event!
                anchorW: rightButton.width
                anchorH: rightButton.height
                anchorRadius: rightButton.radius

                popupWidth: 200
                popupHeight: 250
                liquidColor: Qt.rgba(0.2, 0.25, 0.35, 0.9)

                popupContent: Component {
                    Rectangle {
                        anchors.fill: parent; color: "transparent"
                        Text { anchors.centerIn: parent; text: "Right Tools"; color: "white" }
                    }
                }
            }
        }
    }
}