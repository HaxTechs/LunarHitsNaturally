pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

// ─────────────────────────────────────────────────────────────────────────────
// LiquidTrigger
//
// Test trigger for the bar. Drop into any bar section.
// Shows a pill that morphs into a liquid popup on click.
//
// In BarContent.qml:
//   LiquidTrigger {
//       screenModel: root.screenModel
//       barEdgeY: 0          // Y of the bar's bottom edge in screen coords
//       anchors.right: clockSection.left
//       anchors.rightMargin: 12
//       anchors.verticalCenter: parent.verticalCenter
//   }
// ─────────────────────────────────────────────────────────────────────────────

Item {
    id: root

    required property var  screenModel
    property real          barEdgeY: 52    // bottom of bar in screen coords — adjust

    implicitWidth:  trigger.implicitWidth
    implicitHeight: trigger.implicitHeight

    // ── Trigger pill ──────────────────────────────────────────────────────────
    Rectangle {
        id: trigger

        implicitWidth:  72
        implicitHeight: 26
        radius:         height / 2
        color:          popup.isOpen ? "#3a3d4f" : "#2a2d3e"

        Behavior on color { ColorAnimation { duration: 160 } }

        Text {
            anchors.centerIn: parent
            text:           "☰  Test"
            color:          "#c7d0ff"
            font.pixelSize: 11
            font.weight:    Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape:  Qt.PointingHandCursor
            onClicked: {
                // Sample screen position fresh on every click
                const pt = trigger.mapToGlobal(0, 0)
                popup.anchorScreenX = pt.x
                popup.anchorScreenY = pt.y
                popup.anchorW       = trigger.width
                popup.anchorH       = trigger.height
                popup.toggle()
            }
        }
    }

    // ── Liquid popup ──────────────────────────────────────────────────────────
    LiquidPopup {
        id: popup

        screenModel: root.screenModel
        barEdgeY:    root.barEdgeY

        expandDown:  true    // top bar — change to expandUp for bottom bar
        expandUp:    false
        expandLeft:  false
        expandRight: false

        anchorRadius: trigger.radius
        liquidColor:  "#1e2130"

        popupWidth:  300
        popupHeight: 260

        popupContent: Component {
            ColumnLayout {
                spacing: 10

                Text {
                    text:            "Liquid Popup"
                    color:           "#c7d0ff"
                    font.pixelSize:  14
                    font.weight:     Font.DemiBold
                    Layout.fillWidth: true
                }

                Rectangle {
                    Layout.fillWidth:   true
                    height:             1
                    color:              "#ffffff18"
                }

                Text {
                    text:            "Goo is working ✓\nReplace this with real content."
                    color:           "#9aa0c0"
                    font.pixelSize:  12
                    wrapMode:        Text.WordWrap
                    Layout.fillWidth: true
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth:    true
                    Layout.preferredHeight: 34
                    radius:              10
                    color:               Qt.rgba(0.62, 0.70, 1.0, 0.18)

                    Text {
                        anchors.centerIn: parent
                        text:            "Close"
                        color:           "#c7d0ff"
                        font.pixelSize:  12
                        font.weight:     Font.Medium
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked:    popup.close()
                    }
                }
            }
        }
    }
}
