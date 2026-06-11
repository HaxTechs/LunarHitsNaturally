//@ pragma UseQApplication
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: shell

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: root

            required property var modelData

            // ── Geometry ──────────────────────────────────────────────────────
            readonly property real barWidth:   Math.min(width - 32, 760)
            readonly property real barHeight:  34
            readonly property real barX:       (width - barWidth) / 2
            readonly property real barY:       18
            readonly property real barRadius:  17

            readonly property real chipWidth:  168
            readonly property real chipHeight: 25
            readonly property real chipX:      barX + 18
            readonly property real chipY:      barY + (barHeight - chipHeight) / 2

            readonly property real panelWidth:  Math.min(width * 0.40, 460)
            readonly property real panelHeight: Math.min(height * 0.40, 300)

            // Body grows from chip position — no horizontal drift
            readonly property real bodyX:      chipX
            readonly property real bodyY:      chipY + ((barY + barHeight + 10 - chipY) * progress)
            readonly property real bodyWidth:  chipWidth  + ((panelWidth  - chipWidth)  * progress)
            readonly property real bodyHeight: chipHeight + ((panelHeight - chipHeight) * progress)
            readonly property real bodyRadius: (chipHeight / 2) + ((28 - chipHeight / 2) * progress)

            // ── Colours ───────────────────────────────────────────────────────
            readonly property color surfaceColor: Qt.rgba(0.13, 0.14, 0.19, 0.82)

            // ── Goo tuning ────────────────────────────────────────────────────
            property real blurRadius:    28.0   // wider = fatter neck
            property real threshold:      0.32  // lower  = more goo survives
            property real edgeSoftness:   0.04
            property real colorBoost:     1.55  // pumps alpha field
            property real neckPull:       1.20  // saturation in neck zone

            // Live tuning — adjust with sliders at bottom right
            property bool showTuner: true

            // ── State ─────────────────────────────────────────────────────────
            property real progress: 0
            property bool expanded: false

            screen:        modelData
            color:         "transparent"
            exclusiveZone: 0
            WlrLayershell.namespace:     "quickshell:liquidbar-lab"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            anchors { top: true; bottom: true; left: true; right: true }

            function toggle() { expanded = !expanded }

            onExpandedChanged: {
                anim.stop()
                anim.to = expanded ? 1 : 0
                anim.restart()
            }

            NumberAnimation {
                id: anim
                target: root
                property: "progress"
                duration: 760
                easing.type: Easing.InOutQuint
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.toggle()
            }

            // ── Stage 1: Opaque white shapes ──────────────────────────────────
            Item {
                id: sourceContainer
                anchors.fill: parent
                visible: false
                layer.enabled: true
                layer.smooth: true

                // Bar
                Rectangle {
                    x: root.barX; y: root.barY
                    width: root.barWidth; height: root.barHeight
                    radius: root.barRadius
                    color: "white"
                }

                // Morphing body — same color, shader merges them
                Rectangle {
                    x: root.bodyX; y: root.bodyY
                    width: root.bodyWidth; height: root.bodyHeight
                    radius: root.bodyRadius
                    color: "white"
                }
            }

            // ── Stage 2: Blur ─────────────────────────────────────────────────
            MultiEffect {
                id: blurredSource
                anchors.fill: parent
                source: sourceContainer
                visible: false
                layer.enabled: true
                layer.smooth: true
                blurEnabled:    true
                blur:           1.0
                blurMax:        root.blurRadius
                blurMultiplier: 0.0
            }

            // ── Stage 3: Threshold → liquid mask ─────────────────────────────
            ShaderEffect {
                id: liquidMask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                layer.smooth: true

                property variant source:      blurredSource
                property real    threshold:    root.threshold
                property real    edgeSoftness: root.edgeSoftness
                property real    colorBoost:   root.colorBoost
                property real    neckPull:     root.neckPull

                fragmentShader: Qt.resolvedUrl("shaders/liquid.frag.qsb")
            }

            // ── Stage 4: Translucent fill + mask ──────────────────────────────
            Rectangle {
                id: fillLayer
                anchors.fill: parent
                color: root.surfaceColor
                visible: false
                layer.enabled: true
                layer.smooth: true
            }

            MultiEffect {
                anchors.fill: parent
                source: fillLayer
                maskEnabled:      true
                maskSource:       liquidMask
                maskThresholdMin: root.threshold * 1.2
                maskSpreadAtMin:  1.0
            }

            // ── Drop shadow ───────────────────────────────────────────────────
            RectangularShadow {
                x: root.bodyX; y: root.bodyY
                width: root.bodyWidth; height: root.bodyHeight
                radius: root.bodyRadius
                blur: 32; spread: 0
                offset: Qt.vector2d(0, 10)
                color: Qt.rgba(0, 0, 0, 0.35 * Math.max(root.progress, 0.06))
                cached: false
            }

            // ── Bar chip content ──────────────────────────────────────────────
            Item {
                x: root.chipX; y: root.chipY
                width: root.chipWidth; height: root.chipHeight
                opacity: Math.max(0, 1 - root.progress * 1.6)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 9
                    anchors.rightMargin: 9
                    spacing: 7

                    Rectangle {
                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: 12; implicitHeight: 12
                        radius: width / 2; color: "#c7d0ff"
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: 4; implicitHeight: 4
                        radius: 2; color: "#d9defe"; opacity: 0.82
                    }

                    Text {
                        Layout.fillWidth: true
                        text: "Quick note"
                        color: "#eef1ff"
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // ── Panel content ─────────────────────────────────────────────────
            Item {
                x: root.bodyX + 12; y: root.bodyY + 12
                width:   Math.max(0, root.bodyWidth  - 24)
                height:  Math.max(0, root.bodyHeight - 24)
                opacity: Math.max(0, (root.progress - 0.30) / 0.70)
                visible: opacity > 0.001

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 34
                            topLeftRadius: 16; bottomLeftRadius: 16
                            topRightRadius: 7;  bottomRightRadius: 7
                            color: Qt.rgba(1, 0.35, 0.38, 0.28)
                            Text {
                                anchors.centerIn: parent
                                text: "Delete"; color: "#ff9aa0"
                                font.pixelSize: 12; font.weight: Font.DemiBold
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 34
                            topLeftRadius: 7;  bottomLeftRadius: 7
                            topRightRadius: 16; bottomRightRadius: 16
                            color: Qt.rgba(0.62, 0.7, 1, 0.34)
                            Text {
                                anchors.centerIn: parent
                                text: "New note"; color: "#eef1ff"
                                font.pixelSize: 12; font.weight: Font.DemiBold
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 20
                        color: Qt.rgba(1, 1, 1, 0.06)
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.08)

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 48
                            text: "Your note here..."
                            color: "#eef1ff"; opacity: 0.45
                            font.pixelSize: 13
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
            }

            // ── Live tuner ────────────────────────────────────────────────────
            Item {
                visible: root.showTuner
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 16
                width: 280
                height: tunerCol.implicitHeight + 20

                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: Qt.rgba(0, 0, 0, 0.72)
                    border.width: 1
                    border.color: Qt.rgba(1,1,1,0.08)
                }

                Column {
                    id: tunerCol
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    anchors.margins: 12
                    spacing: 6

                    // Helper component
                    component TuneRow: Column {
                        property string label: ""
                        property real value: 0
                        property real from: 0
                        property real to: 1
                        property real step: 0.01
                        signal changed(real v)
                        width: parent.width
                        spacing: 1
                        Text {
                            text: label + ": " + value.toFixed(2)
                            color: "#c7d0ff"; font.pixelSize: 10
                        }
                        Slider {
                            width: parent.width
                            from: parent.from; to: parent.to
                            stepSize: parent.step
                            value: parent.value
                            onMoved: parent.changed(value)
                            background: Rectangle {
                                x: 0; y: (parent.height - height) / 2
                                width: parent.width; height: 3; radius: 2
                                color: "#ffffff18"
                                Rectangle {
                                    width: parent.width * parent.parent.visualPosition
                                    height: parent.height; radius: 2
                                    color: "#8fa4ff"
                                }
                            }
                            handle: Rectangle {
                                x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                                y: (parent.height - height) / 2
                                width: 12; height: 12; radius: 6
                                color: "#c7d0ff"
                            }
                        }
                    }

                    TuneRow {
                        label: "blurRadius"
                        value: root.blurRadius
                        from: 4; to: 48; step: 0.5
                        onChanged: v => root.blurRadius = v
                    }
                    TuneRow {
                        label: "threshold"
                        value: root.threshold
                        from: 0.1; to: 0.7; step: 0.01
                        onChanged: v => root.threshold = v
                    }
                    TuneRow {
                        label: "edgeSoftness"
                        value: root.edgeSoftness
                        from: 0.01; to: 0.15; step: 0.005
                        onChanged: v => root.edgeSoftness = v
                    }
                    TuneRow {
                        label: "colorBoost"
                        value: root.colorBoost
                        from: 1.0; to: 2.5; step: 0.05
                        onChanged: v => root.colorBoost = v
                    }
                    TuneRow {
                        label: "neckPull"
                        value: root.neckPull
                        from: 0.0; to: 3.0; step: 0.05
                        onChanged: v => root.neckPull = v
                    }

                    Text {
                        text: "progress: " + root.progress.toFixed(3)
                        color: "#ffffff40"; font.pixelSize: 10
                    }
                }
            }

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    root.expanded = false; event.accepted = true
                } else if (event.key === Qt.Key_Space || event.key === Qt.Key_Return) {
                    root.toggle(); event.accepted = true
                }
            }
        }
    }
}
